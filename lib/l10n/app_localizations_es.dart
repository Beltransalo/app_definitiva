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

  @override
  String get inventoryNewInStore => 'Nuevo en Tienda';

  @override
  String get inventoryNewInWarehouse => 'Nuevo en Almacén';

  @override
  String get productNewTitle => 'Nuevo producto';

  @override
  String productCatalogSubtitle(String location) {
    return 'Catálogo general · $location';
  }

  @override
  String get productCreateNew => 'Crear nuevo';

  @override
  String get productAddExisting => 'Agregar existente';

  @override
  String get productTabGeneralStock => 'General y Stock';

  @override
  String get productTabPricesPos => 'Precios y POS';

  @override
  String get productTabCostControl => 'Costo y Control';

  @override
  String get productTabAdvanced => 'Avanzado';

  @override
  String get productIdentityTitle => 'Identidad del producto';

  @override
  String get productRequiredBadge => 'Obligatorio';

  @override
  String get productPhotoAdd => '+ Foto';

  @override
  String get productNameLabel => 'Nombre del producto *';

  @override
  String get productNameRequired => 'Ingresa el nombre del producto.';

  @override
  String get productSkuLabel => 'SKU / Código interno *';

  @override
  String get productSkuRequired => 'Ingresa el SKU.';

  @override
  String get productAuto => 'Auto';

  @override
  String get productBarcodesLabel => 'Código de barras (opcional)';

  @override
  String productBarcodesAssociated(int count) {
    return '$count asociado(s)';
  }

  @override
  String get productBarcodeHint => 'Escanear o escribir código...';

  @override
  String get productCamera => 'Cámara';

  @override
  String get productGenerateBarcode => 'Generar código';

  @override
  String get productAddBarcode => 'Asociar código';

  @override
  String get productRemoveBarcode => 'Quitar código';

  @override
  String get productBarcodeInvalid =>
      'El código de barras debe tener entre 8 y 14 dígitos.';

  @override
  String get productBarcodeDuplicate => 'Ese código ya está agregado.';

  @override
  String get productScannerTitle => 'Escanear código de barras';

  @override
  String get productScannerHint => 'Apunta la cámara al código de barras';

  @override
  String get productScannerError =>
      'No se pudo usar la cámara. Revisa el permiso o escribe el código.';

  @override
  String get productScannerClose => 'Cerrar escáner';

  @override
  String productScannerDone(String code) {
    return 'Código escaneado: $code';
  }

  @override
  String get productPhotoSheetTitle => 'Imagen del producto';

  @override
  String get productPhotoTake => 'Tomar foto';

  @override
  String get productPhotoGallery => 'Galería';

  @override
  String get productPhotoRemove => 'Quitar imagen actual';

  @override
  String get productPhotoChange => 'Cambiar';

  @override
  String get productPhotoInvalid =>
      'La foto debe ser JPG, PNG o WEBP y pesar máximo 2 MB.';

  @override
  String get productPhotoPickError =>
      'No se pudo abrir la cámara o la galería. Revisa el permiso.';

  @override
  String get productPhotoUploadTitle => 'El producto se guardó';

  @override
  String get productPhotoUploadError => 'No se pudo subir la foto.';

  @override
  String get productPhotoRetry => 'Reintentar';

  @override
  String get productPhotoSkip => 'Seguir sin foto';

  @override
  String get productCategoryLabel => 'Categoría';

  @override
  String get productSubcategoryLabel => 'Subcategoría';

  @override
  String get productNoCategory => 'Sin categoría';

  @override
  String get productNoSubcategory => 'Sin subcategoría';

  @override
  String get productAddCategoryTooltip => 'Crear categoría';

  @override
  String get productAddSubcategoryTooltip => 'Crear subcategoría';

  @override
  String get productNewCategoryTitle => 'Nueva categoría';

  @override
  String get productNewSubcategoryTitle => 'Nueva subcategoría';

  @override
  String get productCategoryNameLabel => 'Nombre';

  @override
  String get productCategoryNameRequired => 'Ingresa el nombre.';

  @override
  String get productSelectCategoryFirst => 'Selecciona una categoría primero.';

  @override
  String get productSupplierLabel => 'Proveedor';

  @override
  String get productNoSupplier => 'Sin proveedor';

  @override
  String get productBrandLabel => 'Marca';

  @override
  String get productBrandHint => 'Ej: Fino';

  @override
  String get productTypeLabel => 'Tipo de producto';

  @override
  String get productTypePhysical => 'Producto físico';

  @override
  String get productTypeRawMaterial => 'Materia prima';

  @override
  String get productTypeConsumable => 'Consumible';

  @override
  String get productTypeService => 'Servicio';

  @override
  String get productUnitLabel => 'Unidad de medida';

  @override
  String get productUnitUnit => 'Unidad';

  @override
  String get productUnitBox => 'Caja';

  @override
  String get productUnitPack => 'Paquete';

  @override
  String get productUnitKg => 'Kilogramo';

  @override
  String get productUnitLiter => 'Litro';

  @override
  String get productUnitMeter => 'Metro';

  @override
  String get productDescriptionLabel => 'Descripción';

  @override
  String get productDescriptionHint =>
      'Descripción breve, empaque o notas (opcional)...';

  @override
  String productStockTitle(String location) {
    return 'Stock · $location';
  }

  @override
  String get productPositionLabel => 'Posición';

  @override
  String get productPositionHint => 'Elegir o escribir posición';

  @override
  String get productChoosePosition => 'Elegir posición existente';

  @override
  String get productQuantityLabel => 'Cantidad';

  @override
  String get productSummaryPhysical => 'Físico';

  @override
  String get productSummaryReserve => 'Reserva';

  @override
  String get productSummaryCommitted => 'Comprom.';

  @override
  String get productSummaryAvailable => 'Disponible';

  @override
  String get productServiceNoStock =>
      'Los servicios no requieren inventario físico ni ubicaciones.';

  @override
  String get productSaveAnotherTitle => 'Guardar y crear otro producto';

  @override
  String get productSaveAnotherSubtitle =>
      'Elige cómo iniciar el siguiente registro';

  @override
  String get productSaveSameData => 'Con los mismos datos';

  @override
  String get productSaveSameDataHint =>
      'Mantiene categoría, precios y stock; solo cambias nombre, SKU y foto';

  @override
  String get productSaveBlank => 'En blanco (desde cero)';

  @override
  String get productSaveBlankHint =>
      'Guarda el actual y limpia todos los campos';

  @override
  String get productSaveAnotherButton => 'Guardar y otro';

  @override
  String get productSaveButton => 'Guardar producto';

  @override
  String productSaved(String location) {
    return 'Producto creado en $location';
  }

  @override
  String get productErrorDuplicate =>
      'El SKU o código de barras ya está registrado.';

  @override
  String get productErrorForbidden =>
      'No tienes permiso para registrar productos.';

  @override
  String get productErrorOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get productErrorGeneric =>
      'No se pudo guardar el producto. Inténtalo de nuevo.';

  @override
  String get productLoadError =>
      'No se pudieron cargar los datos del producto.';

  @override
  String get productStockInvalid =>
      'La cantidad debe ser un número entero mayor o igual a 0.';

  @override
  String get productCostsPricesTitle => 'Costos y precios en Tienda';

  @override
  String get productLocalBadge => 'Local';

  @override
  String get productCostLabel => 'Costo adquisición (Bs.)';

  @override
  String get productPriceLabel => 'Precio venta normal (Bs.)';

  @override
  String get productAmountPlaceholder => '0.00';

  @override
  String productBsValue(String value) {
    return 'Bs. $value';
  }

  @override
  String get productPriceTiersTitle => 'Niveles de precio (POS)';

  @override
  String get productPriceTiersHint =>
      'Se aplican solos en POS según la cantidad.';

  @override
  String get productAddTierButton => '+ Nivel';

  @override
  String get productTierLabelHint => 'Ej: Docena';

  @override
  String get productTierFromHint => 'Desde';

  @override
  String get productTierPriceHint => 'Bs.';

  @override
  String get productRemoveTierTooltip => 'Quitar nivel';

  @override
  String get productQuickButtonsTitle => 'Botones de venta rápida';

  @override
  String get productQuickButtonsHint =>
      'Cantidades sugeridas para vender con un toque en POS.';

  @override
  String get productAddQuickButton => '+ Botón';

  @override
  String get productQuickButtonLabelHint => 'Etiqueta (opcional)';

  @override
  String get productQuickButtonQtyHint => 'Cantidad';

  @override
  String get productRemoveQuickButtonTooltip => 'Quitar botón';

  @override
  String get productSalesConfigTitle => 'Configuración de ventas en Tienda';

  @override
  String get productPosAvailable => 'Disponible en POS';

  @override
  String get productPosAvailableHint => 'Visible para cobro inmediato en caja';

  @override
  String get productSalesEnabled => 'Habilitado para la venta';

  @override
  String get productAllowNoStock => 'Permitir venta sin stock disponible';

  @override
  String get productMinStockAlertLabel => 'Alerta stock mínimo';

  @override
  String get productAvailabilityLabel => 'Disponibilidad';

  @override
  String get productAvailabilityAvailable => 'Disponible';

  @override
  String get productAvailabilityBackorder => 'Bajo pedido';

  @override
  String get productAvailabilityDisplayOnly => 'Solo exhibición';

  @override
  String get productAvailabilityPaused => 'Pausado';

  @override
  String get productWarehouseCostTitle => 'Costo y valoración en Almacén';

  @override
  String get productOptionalBadge => 'Opcional';

  @override
  String get productInitialValuation => 'Valoración inicial';

  @override
  String get productStockLevelsTitle => 'Niveles y control de reposición';

  @override
  String get productStockMinLabel => 'Stock mínimo';

  @override
  String get productStockMaxLabel => 'Stock máximo (opc.)';

  @override
  String get productStockTargetLabel => 'Stock objetivo';

  @override
  String get productReorderPointLabel => 'Punto de reposición';

  @override
  String get productEnableSalePrice => 'Habilitar precios de venta';

  @override
  String get productEnableSalePriceHint => 'Solo si este almacén también vende';

  @override
  String get productWarehousePriceLabel => 'Precio referencial (Bs.)';

  @override
  String get productVariantsTitle => 'Variantes y presentaciones';

  @override
  String get productVariantsHintStore => 'Talla, color, modelo o presentación';

  @override
  String get productVariantsHintWarehouse =>
      'Caja, paquete, formato o presentación';

  @override
  String get productVariantAttrLabel => 'Atributo';

  @override
  String get productAttrPresentation => 'Presentación';

  @override
  String get productAttrSize => 'Talla';

  @override
  String get productAttrColor => 'Color';

  @override
  String get productAttrModel => 'Modelo';

  @override
  String get productAttrMaterial => 'Material';

  @override
  String get productVariantNameHintStore => 'Ej: Rojo / XL';

  @override
  String get productVariantNameHintWarehouse => 'Ej: Caja x 12';

  @override
  String get productVariantSkuHint => 'SKU';

  @override
  String get productVariantPriceHint => 'Precio';

  @override
  String get productVariantCostHint => 'Costo';

  @override
  String get productVariantStockHint => 'Stock';

  @override
  String get productAddVariantButton => '+ Agregar variante';

  @override
  String get productRemoveVariantTooltip => 'Quitar variante';

  @override
  String get productTraceabilityTitle => 'Trazabilidad e inventario avanzado';

  @override
  String get productTrackLot => 'Lote';

  @override
  String get productTrackExpiry => 'Vencim.';

  @override
  String get productTrackSerial => 'Serie';

  @override
  String get productLotCodeHint => 'Código de lote inicial (Ej: LOT-2026)';

  @override
  String get productExpiryDateLabel => 'Vencimiento';

  @override
  String get productExpiryDateHint => 'AAAA-MM-DD';

  @override
  String get productSerialPrefixHint => 'Prefijo de serie (Ej: SN-)';

  @override
  String get productStorageReqLabel => 'Requisitos de almacenamiento';

  @override
  String get productStorageReqHint => 'Ej: Lugar seco, refrigerado 4°C...';

  @override
  String get productDistRulesLabel => 'Reglas de distribución';

  @override
  String get productDistRulesHint => 'Ej: Despachar en cajas de 12 uds';

  @override
  String get productCurrencyLabel => 'Moneda';

  @override
  String get productCurrencyBob => 'BOB (Bs.)';

  @override
  String get productCurrencyUsd => 'USD (\$)';

  @override
  String get productCurrencyEur => 'EUR (€)';

  @override
  String get productTaxLabel => 'Impuesto';

  @override
  String get productTaxNone => 'Sin impuesto';

  @override
  String get productTaxIva => 'IVA 13%';

  @override
  String get productTaxIt => 'IT 3%';

  @override
  String get productTechInfoLabel => 'Información técnica';

  @override
  String get productTechInfoHint => 'Especificaciones, peso, medidas...';

  @override
  String get productStatusLabel => 'Estado en catálogo';

  @override
  String get productStatusActive => 'Activo';

  @override
  String get productStatusInactive => 'Inactivo';

  @override
  String get productCostInvalid =>
      'El costo debe ser un monto válido con hasta 2 decimales.';

  @override
  String get productPriceInvalid =>
      'El precio debe ser un monto válido con hasta 6 decimales.';

  @override
  String get productPriceRequiredForLevels =>
      'Ingresa el precio venta normal para usar niveles de precio.';

  @override
  String get productTierFromInvalid =>
      'El \'Desde\' de cada nivel debe ser un número entero mayor o igual a 2.';

  @override
  String get productTierFromDuplicate =>
      'No puede haber niveles con el mismo \'Desde\'.';

  @override
  String get productTierPriceInvalid =>
      'Ingresa un precio válido para cada nivel.';

  @override
  String get productQuickButtonQtyInvalid =>
      'La cantidad de cada botón de venta rápida debe ser mayor a 0.';

  @override
  String get productQuickButtonQtyDuplicate =>
      'No puede haber botones de venta rápida con la misma cantidad.';

  @override
  String get productStockLevelInvalid =>
      'Los niveles de stock deben ser números enteros mayores o iguales a 0.';

  @override
  String get productVariantPriceInvalid =>
      'El precio o costo de la variante no es válido.';

  @override
  String get productVariantStockInvalid =>
      'El stock de la variante debe ser un entero mayor o igual a 0.';

  @override
  String get inventoryFilterAll => 'Todos';

  @override
  String get inventoryFilterLowStock => 'Stock bajo';

  @override
  String get inventoryFilterOutOfStock => 'Agotados';

  @override
  String inventoryStatNormal(int count) {
    return '$count normales';
  }

  @override
  String get inventoryStatLowHint => 'Por reponer';

  @override
  String get inventoryStatOutHint => 'Sin stock';

  @override
  String get inventoryFloorValueLabel => 'Valor en piso (Tienda):';

  @override
  String get inventoryCostWord => 'costo';

  @override
  String get inventoryValueMissing => '—';

  @override
  String get inventoryToolScan => 'Escanear';

  @override
  String get inventoryToolCount => 'Conteo';

  @override
  String get inventoryToolTransfer => 'Transferir';

  @override
  String get inventoryToolHistory => 'Historial';

  @override
  String get inventorySearchHint => 'Buscar por nombre, SKU o bin...';

  @override
  String get inventoryClearSearch => 'Limpiar búsqueda';

  @override
  String get inventoryViewCards => 'Vista tarjetas';

  @override
  String get inventoryViewTable => 'Vista tabla';

  @override
  String inventoryBinLabel(String position) {
    return 'Bin $position';
  }

  @override
  String get inventoryStatusNormal => 'Normal';

  @override
  String get inventoryStatusLow => 'Stock bajo';

  @override
  String get inventoryStatusOut => 'Agotado';

  @override
  String get inventoryPriceLabel => 'Precio';

  @override
  String get inventoryNoPrice => 'Sin precio';

  @override
  String inventoryCostSeparator(String cost) {
    return '· $cost';
  }

  @override
  String get inventoryStockLabel => 'Existencias';

  @override
  String inventoryStockValue(int count, int reserved) {
    return '$count uds (Res: $reserved)';
  }

  @override
  String get inventoryKardex => 'Kardex';

  @override
  String get inventoryEdit => 'Editar';

  @override
  String get inventoryAdjust => 'Ajustar';

  @override
  String get inventoryEmptyTitle => 'Sin resultados';

  @override
  String get inventoryEmptyMessage => 'Ajusta el filtro o la búsqueda.';

  @override
  String get inventoryTableProduct => 'Producto';

  @override
  String get inventoryTableSku => 'SKU';

  @override
  String get inventoryTableBin => 'Bin';

  @override
  String get inventoryTableStock => 'Stock';

  @override
  String get inventoryTableReserved => 'Reserv.';

  @override
  String get inventoryTableCost => 'Costo';

  @override
  String get inventoryTableUnit => 'Unidad';

  @override
  String get inventoryTableWholesale => 'Mayor';

  @override
  String get inventoryTableVolume => 'Volumen';

  @override
  String warehouseSubtitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems',
      one: '1 ítem',
      zero: '0 ítems',
    );
    return '$name · $_temp0';
  }

  @override
  String get warehouseStatSkus => 'SKUs';

  @override
  String get warehouseStatStock => 'Existencias';

  @override
  String get warehouseStatStockHint => 'unidades';

  @override
  String get warehouseStatRestock => 'Reponer';

  @override
  String get warehouseStatRestockHint => 'Bajo o agotado';

  @override
  String get warehouseInvestedLabel => 'Invertido (costo)';

  @override
  String get warehouseToolExport => 'Exportar';

  @override
  String warehouseAisleTitle(String letter) {
    return 'Pasillo $letter';
  }

  @override
  String get warehouseNoAisle => 'Sin pasillo';

  @override
  String warehouseProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: '0 productos',
    );
    return '$_temp0';
  }

  @override
  String get warehouseNewProduct => 'Nuevo producto';

  @override
  String warehouseCardMeta(String sku) {
    return '$sku · Res: 0 uds';
  }

  @override
  String warehouseCardCost(String cost) {
    return 'Costo $cost';
  }

  @override
  String get warehouseStockPhysical => 'Stock físico';

  @override
  String warehouseStockMinimum(int count, int minimum) {
    return '$count / mín. $minimum uds';
  }

  @override
  String get warehouseAddButton => '+ Almacén';

  @override
  String get warehouseRegisterTitle => 'Registrar almacén';

  @override
  String get warehouseNameHint => 'Ej: Depósito Sur';

  @override
  String get warehouseSaveButton => 'Guardar almacén';

  @override
  String get warehouseCreated => 'Almacén creado';

  @override
  String get warehouseErrorDuplicate => 'Ya existe un almacén con ese nombre';

  @override
  String get warehouseErrorInvalidName =>
      'El nombre debe tener entre 1 y 80 caracteres';

  @override
  String get warehouseErrorForbidden =>
      'No tienes permiso para crear almacenes';

  @override
  String get warehouseErrorOffline =>
      'Necesitas internet para crear un almacén';

  @override
  String get warehouseErrorUnknown =>
      'No se pudo crear el almacén. Inténtalo de nuevo.';

  @override
  String get warehouseStatSkusHint => 'En almacén';

  @override
  String get transferTitle => 'Transferir stock';

  @override
  String transferOriginSubtitle(String name) {
    return 'Origen: $name';
  }

  @override
  String get transferScanTooltip => 'Escanear código de barras';

  @override
  String get transferSelectProduct => 'Elegir producto';

  @override
  String get transferChangeProduct => 'Cambiar producto';

  @override
  String get transferPickerTitle => 'Seleccionar producto a transferir';

  @override
  String get transferPickerSearchHint => 'Buscar por nombre o SKU...';

  @override
  String get transferPickerEmpty => 'Sin resultados';

  @override
  String transferProductMetaUnit(String unit) {
    return 'Unidad: $unit';
  }

  @override
  String transferAvailableInOrigin(String value) {
    return 'Disponible en origen: $value';
  }

  @override
  String get transferQuantityTitle => 'Cantidad a transferir';

  @override
  String transferMax(String value) {
    return 'Máx: $value';
  }

  @override
  String transferQuantityOf(String value) {
    return '/ $value';
  }

  @override
  String get transferQtyMax => 'Máx';

  @override
  String get transferOriginLabel => 'Ubicación de origen';

  @override
  String get transferDestinationLabel => 'Ubicación de destino';

  @override
  String transferCurrentStock(String value) {
    return 'Stock actual: $value';
  }

  @override
  String transferLocationWithRack(String name, String rack) {
    return '$name (Pasillo $rack)';
  }

  @override
  String get transferNoteLabel => 'Nota (opcional)';

  @override
  String get transferNoteHint => 'Ej. Reposición de vitrina / pedido urgente';

  @override
  String get transferCancel => 'Cancelar';

  @override
  String get transferConfirm => 'Confirmar transferencia';

  @override
  String get transferSuccess => 'Transferencia registrada';

  @override
  String get transferScanNotFound =>
      'No se encontró un producto con ese código.';

  @override
  String get transferNoProducts => 'No hay productos disponibles.';

  @override
  String get transferNeedTwoLocations =>
      'Necesitas al menos dos ubicaciones para transferir.';

  @override
  String get transferNoReason =>
      'No hay un motivo disponible para esta transferencia.';

  @override
  String get transferStockError => 'No se pudo cargar el stock del producto.';

  @override
  String get transferExpiredTitle => 'Confirmar transferencia con vencidos';

  @override
  String get transferExpiredMessage =>
      'Esta transferencia incluye lotes vencidos. ¿Quieres continuar?';

  @override
  String get transferExpiredConfirm => 'Confirmar';

  @override
  String get transferErrorInsufficientStock =>
      'Stock insuficiente en la ubicación de origen.';

  @override
  String get transferErrorSameLocation =>
      'El origen y el destino deben ser diferentes.';

  @override
  String get transferErrorTextRequired => 'Escribe una nota para este motivo.';

  @override
  String get transferErrorInvalid =>
      'Los datos de la transferencia no son válidos.';

  @override
  String get transferErrorForbidden =>
      'No tienes permiso para transferir stock.';

  @override
  String get transferErrorOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get transferErrorUnknown =>
      'No se pudo registrar la transferencia. Inténtalo de nuevo.';
}
