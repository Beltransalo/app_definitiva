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

  @override
  String get inventoryNewInStore => 'New in Store';

  @override
  String get inventoryNewInWarehouse => 'New in Warehouse';

  @override
  String get productNewTitle => 'New product';

  @override
  String productCatalogSubtitle(String location) {
    return 'General catalog · $location';
  }

  @override
  String get productCreateNew => 'Create new';

  @override
  String get productAddExisting => 'Add existing';

  @override
  String get productTabGeneralStock => 'General & Stock';

  @override
  String get productTabPricesPos => 'Prices & POS';

  @override
  String get productTabCostControl => 'Cost & Control';

  @override
  String get productTabAdvanced => 'Advanced';

  @override
  String get productIdentityTitle => 'Product identity';

  @override
  String get productRequiredBadge => 'Required';

  @override
  String get productPhotoAdd => '+ Photo';

  @override
  String get productNameLabel => 'Product name *';

  @override
  String get productNameRequired => 'Enter the product name.';

  @override
  String get productSkuLabel => 'SKU / Internal code *';

  @override
  String get productSkuRequired => 'Enter the SKU.';

  @override
  String get productAuto => 'Auto';

  @override
  String get productBarcodesLabel => 'Barcode (optional)';

  @override
  String productBarcodesAssociated(int count) {
    return '$count linked';
  }

  @override
  String get productBarcodeHint => 'Scan or type a code...';

  @override
  String get productCamera => 'Camera';

  @override
  String get productGenerateBarcode => 'Generate code';

  @override
  String get productAddBarcode => 'Link code';

  @override
  String get productRemoveBarcode => 'Remove code';

  @override
  String get productBarcodeInvalid => 'Barcode must be 8 to 14 digits.';

  @override
  String get productBarcodeDuplicate => 'That code is already added.';

  @override
  String get productScannerTitle => 'Scan barcode';

  @override
  String get productScannerHint => 'Point the camera at the barcode';

  @override
  String get productScannerError =>
      'Camera unavailable. Check the permission or type the code.';

  @override
  String get productScannerClose => 'Close scanner';

  @override
  String productScannerDone(String code) {
    return 'Scanned code: $code';
  }

  @override
  String get productPhotoSheetTitle => 'Product image';

  @override
  String get productPhotoTake => 'Take photo';

  @override
  String get productPhotoGallery => 'Gallery';

  @override
  String get productPhotoRemove => 'Remove current image';

  @override
  String get productPhotoChange => 'Change';

  @override
  String get productPhotoInvalid =>
      'Photo must be JPG, PNG or WEBP, up to 2 MB.';

  @override
  String get productPhotoPickError =>
      'Could not open camera or gallery. Check the permission.';

  @override
  String get productPhotoUploadTitle => 'Product saved';

  @override
  String get productPhotoUploadError => 'The photo could not be uploaded.';

  @override
  String get productPhotoRetry => 'Retry';

  @override
  String get productPhotoSkip => 'Continue without photo';

  @override
  String get productCategoryLabel => 'Category';

  @override
  String get productSubcategoryLabel => 'Subcategory';

  @override
  String get productNoCategory => 'No category';

  @override
  String get productNoSubcategory => 'No subcategory';

  @override
  String get productAddCategoryTooltip => 'Create category';

  @override
  String get productAddSubcategoryTooltip => 'Create subcategory';

  @override
  String get productNewCategoryTitle => 'New category';

  @override
  String get productNewSubcategoryTitle => 'New subcategory';

  @override
  String get productCategoryNameLabel => 'Name';

  @override
  String get productCategoryNameRequired => 'Enter a name.';

  @override
  String get productSelectCategoryFirst => 'Select a category first.';

  @override
  String get productSupplierLabel => 'Supplier';

  @override
  String get productNoSupplier => 'No supplier';

  @override
  String get productBrandLabel => 'Brand';

  @override
  String get productBrandHint => 'e.g. Fino';

  @override
  String get productTypeLabel => 'Product type';

  @override
  String get productTypePhysical => 'Physical product';

  @override
  String get productTypeRawMaterial => 'Raw material';

  @override
  String get productTypeConsumable => 'Consumable';

  @override
  String get productTypeService => 'Service';

  @override
  String get productUnitLabel => 'Unit of measure';

  @override
  String get productUnitUnit => 'Unit';

  @override
  String get productUnitBox => 'Box';

  @override
  String get productUnitPack => 'Pack';

  @override
  String get productUnitKg => 'Kilogram';

  @override
  String get productUnitLiter => 'Liter';

  @override
  String get productUnitMeter => 'Meter';

  @override
  String get productDescriptionLabel => 'Description';

  @override
  String get productDescriptionHint =>
      'Short description, packaging or notes (optional)...';

  @override
  String productStockTitle(String location) {
    return 'Stock · $location';
  }

  @override
  String get productPositionLabel => 'Position';

  @override
  String get productPositionHint => 'Choose or type a position';

  @override
  String get productChoosePosition => 'Choose existing position';

  @override
  String get productQuantityLabel => 'Quantity';

  @override
  String get productSummaryPhysical => 'Physical';

  @override
  String get productSummaryReserve => 'Reserved';

  @override
  String get productSummaryCommitted => 'Committed';

  @override
  String get productSummaryAvailable => 'Available';

  @override
  String get productServiceNoStock =>
      'Services do not require physical inventory or locations.';

  @override
  String get productSaveAnotherTitle => 'Save and create another product';

  @override
  String get productSaveAnotherSubtitle =>
      'Choose how to start the next record';

  @override
  String get productSaveSameData => 'With the same data';

  @override
  String get productSaveSameDataHint =>
      'Keeps category, prices and stock; only change name, SKU and photo';

  @override
  String get productSaveBlank => 'Blank (from scratch)';

  @override
  String get productSaveBlankHint =>
      'Saves the current one and clears all fields';

  @override
  String get productSaveAnotherButton => 'Save & another';

  @override
  String get productSaveButton => 'Save product';

  @override
  String productSaved(String location) {
    return 'Product created in $location';
  }

  @override
  String get productErrorDuplicate =>
      'The SKU or barcode is already registered.';

  @override
  String get productErrorForbidden =>
      'You do not have permission to register products.';

  @override
  String get productErrorOffline =>
      'No connection. Check your internet and try again.';

  @override
  String get productErrorGeneric => 'Could not save the product. Try again.';

  @override
  String get productLoadError => 'Could not load product data.';

  @override
  String get productStockInvalid =>
      'Quantity must be a whole number greater than or equal to 0.';

  @override
  String get productCostsPricesTitle => 'Costs and prices in Store';

  @override
  String get productLocalBadge => 'Local';

  @override
  String get productCostLabel => 'Acquisition cost (Bs.)';

  @override
  String get productPriceLabel => 'Normal sale price (Bs.)';

  @override
  String get productAmountPlaceholder => '0.00';

  @override
  String productBsValue(String value) {
    return 'Bs. $value';
  }

  @override
  String get productPriceTiersTitle => 'Price tiers (POS)';

  @override
  String get productPriceTiersHint =>
      'Apply automatically at POS based on quantity.';

  @override
  String get productAddTierButton => '+ Tier';

  @override
  String get productTierLabelHint => 'e.g. Dozen';

  @override
  String get productTierFromHint => 'From';

  @override
  String get productTierPriceHint => 'Bs.';

  @override
  String get productRemoveTierTooltip => 'Remove tier';

  @override
  String get productQuickButtonsTitle => 'Quick sale buttons';

  @override
  String get productQuickButtonsHint =>
      'Suggested quantities to sell with one tap at POS.';

  @override
  String get productAddQuickButton => '+ Button';

  @override
  String get productQuickButtonLabelHint => 'Label (optional)';

  @override
  String get productQuickButtonQtyHint => 'Quantity';

  @override
  String get productRemoveQuickButtonTooltip => 'Remove button';

  @override
  String get productSalesConfigTitle => 'Store sales settings';

  @override
  String get productPosAvailable => 'Available in POS';

  @override
  String get productPosAvailableHint => 'Visible for immediate checkout';

  @override
  String get productSalesEnabled => 'Enabled for sale';

  @override
  String get productAllowNoStock => 'Allow sale without available stock';

  @override
  String get productMinStockAlertLabel => 'Minimum stock alert';

  @override
  String get productAvailabilityLabel => 'Availability';

  @override
  String get productAvailabilityAvailable => 'Available';

  @override
  String get productAvailabilityBackorder => 'On backorder';

  @override
  String get productAvailabilityDisplayOnly => 'Display only';

  @override
  String get productAvailabilityPaused => 'Paused';

  @override
  String get productWarehouseCostTitle => 'Cost and valuation in Warehouse';

  @override
  String get productOptionalBadge => 'Optional';

  @override
  String get productInitialValuation => 'Initial valuation';

  @override
  String get productStockLevelsTitle => 'Levels and replenishment control';

  @override
  String get productStockMinLabel => 'Minimum stock';

  @override
  String get productStockMaxLabel => 'Maximum stock (optional)';

  @override
  String get productStockTargetLabel => 'Target stock';

  @override
  String get productReorderPointLabel => 'Reorder point';

  @override
  String get productEnableSalePrice => 'Enable sale prices';

  @override
  String get productEnableSalePriceHint => 'Only if this warehouse also sells';

  @override
  String get productWarehousePriceLabel => 'Reference price (Bs.)';

  @override
  String get productVariantsTitle => 'Variants and presentations';

  @override
  String get productVariantsHintStore => 'Size, color, model or presentation';

  @override
  String get productVariantsHintWarehouse =>
      'Box, pack, format or presentation';

  @override
  String get productVariantAttrLabel => 'Attribute';

  @override
  String get productAttrPresentation => 'Presentation';

  @override
  String get productAttrSize => 'Size';

  @override
  String get productAttrColor => 'Color';

  @override
  String get productAttrModel => 'Model';

  @override
  String get productAttrMaterial => 'Material';

  @override
  String get productVariantNameHintStore => 'e.g. Red / XL';

  @override
  String get productVariantNameHintWarehouse => 'e.g. Box x 12';

  @override
  String get productVariantSkuHint => 'SKU';

  @override
  String get productVariantPriceHint => 'Price';

  @override
  String get productVariantCostHint => 'Cost';

  @override
  String get productVariantStockHint => 'Stock';

  @override
  String get productAddVariantButton => '+ Add variant';

  @override
  String get productRemoveVariantTooltip => 'Remove variant';

  @override
  String get productTraceabilityTitle => 'Traceability and advanced inventory';

  @override
  String get productTrackLot => 'Lot';

  @override
  String get productTrackExpiry => 'Expiry';

  @override
  String get productTrackSerial => 'Serial';

  @override
  String get productLotCodeHint => 'Initial lot code (e.g. LOT-2026)';

  @override
  String get productExpiryDateLabel => 'Expiry date';

  @override
  String get productExpiryDateHint => 'YYYY-MM-DD';

  @override
  String get productSerialPrefixHint => 'Serial prefix (e.g. SN-)';

  @override
  String get productStorageReqLabel => 'Storage requirements';

  @override
  String get productStorageReqHint => 'e.g. Dry place, refrigerated 4°C...';

  @override
  String get productDistRulesLabel => 'Distribution rules';

  @override
  String get productDistRulesHint => 'e.g. Dispatch in boxes of 12 units';

  @override
  String get productCurrencyLabel => 'Currency';

  @override
  String get productCurrencyBob => 'BOB (Bs.)';

  @override
  String get productCurrencyUsd => 'USD (\$)';

  @override
  String get productCurrencyEur => 'EUR (€)';

  @override
  String get productTaxLabel => 'Tax';

  @override
  String get productTaxNone => 'No tax';

  @override
  String get productTaxIva => 'VAT 13%';

  @override
  String get productTaxIt => 'IT 3%';

  @override
  String get productTechInfoLabel => 'Technical information';

  @override
  String get productTechInfoHint => 'Specifications, weight, dimensions...';

  @override
  String get productStatusLabel => 'Catalog status';

  @override
  String get productStatusActive => 'Active';

  @override
  String get productStatusInactive => 'Inactive';

  @override
  String get productCostInvalid =>
      'Cost must be a valid amount with up to 2 decimals.';

  @override
  String get productPriceInvalid =>
      'Price must be a valid amount with up to 6 decimals.';

  @override
  String get productPriceRequiredForLevels =>
      'Enter the normal sale price to use price tiers.';

  @override
  String get productTierFromInvalid =>
      'Each tier \'From\' must be a whole number greater than or equal to 2.';

  @override
  String get productTierFromDuplicate =>
      'There cannot be tiers with the same \'From\'.';

  @override
  String get productTierPriceInvalid => 'Enter a valid price for each tier.';

  @override
  String get productQuickButtonQtyInvalid =>
      'Each quick sale button quantity must be greater than 0.';

  @override
  String get productQuickButtonQtyDuplicate =>
      'There cannot be quick sale buttons with the same quantity.';

  @override
  String get productStockLevelInvalid =>
      'Stock levels must be whole numbers greater than or equal to 0.';

  @override
  String get productVariantPriceInvalid =>
      'Variant price or cost is not valid.';

  @override
  String get productVariantStockInvalid =>
      'Variant stock must be a whole number greater than or equal to 0.';

  @override
  String get inventoryFilterAll => 'All';

  @override
  String get inventoryFilterLowStock => 'Low stock';

  @override
  String get inventoryFilterOutOfStock => 'Out of stock';

  @override
  String inventoryStatNormal(int count) {
    return '$count normal';
  }

  @override
  String get inventoryStatLowHint => 'To restock';

  @override
  String get inventoryStatOutHint => 'No stock';

  @override
  String get inventoryFloorValueLabel => 'Floor value (Store):';

  @override
  String get inventoryCostWord => 'cost';

  @override
  String get inventoryValueMissing => '—';

  @override
  String get inventoryToolScan => 'Scan';

  @override
  String get inventoryToolCount => 'Count';

  @override
  String get inventoryToolTransfer => 'Transfer';

  @override
  String get inventoryToolHistory => 'History';

  @override
  String get inventorySearchHint => 'Search by name, SKU or bin...';

  @override
  String get inventoryClearSearch => 'Clear search';

  @override
  String get inventoryViewCards => 'Card view';

  @override
  String get inventoryViewTable => 'Table view';

  @override
  String inventoryBinLabel(String position) {
    return 'Bin $position';
  }

  @override
  String get inventoryStatusNormal => 'Normal';

  @override
  String get inventoryStatusLow => 'Low stock';

  @override
  String get inventoryStatusOut => 'Out of stock';

  @override
  String get inventoryPriceLabel => 'Price';

  @override
  String get inventoryNoPrice => 'No price';

  @override
  String inventoryCostSeparator(String cost) {
    return '· $cost';
  }

  @override
  String get inventoryStockLabel => 'Stock';

  @override
  String inventoryStockValue(int count, int reserved) {
    return '$count units (Res: $reserved)';
  }

  @override
  String get inventoryKardex => 'Kardex';

  @override
  String get inventoryEdit => 'Edit';

  @override
  String get inventoryAdjust => 'Adjust';

  @override
  String get inventoryEmptyTitle => 'No results';

  @override
  String get inventoryEmptyMessage => 'Adjust the filter or search.';

  @override
  String get inventoryTableProduct => 'Product';

  @override
  String get inventoryTableSku => 'SKU';

  @override
  String get inventoryTableBin => 'Bin';

  @override
  String get inventoryTableStock => 'Stock';

  @override
  String get inventoryTableReserved => 'Res.';

  @override
  String get inventoryTableCost => 'Cost';

  @override
  String get inventoryTableUnit => 'Unit';

  @override
  String get inventoryTableWholesale => 'Wholesale';

  @override
  String get inventoryTableVolume => 'Volume';

  @override
  String warehouseSubtitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: '0 items',
    );
    return '$name · $_temp0';
  }

  @override
  String get warehouseStatSkus => 'SKUs';

  @override
  String get warehouseStatStock => 'Stock';

  @override
  String get warehouseStatStockHint => 'units';

  @override
  String get warehouseStatRestock => 'Restock';

  @override
  String get warehouseStatRestockHint => 'Low or out';

  @override
  String get warehouseInvestedLabel => 'Invested (cost)';

  @override
  String get warehouseToolExport => 'Export';

  @override
  String warehouseAisleTitle(String letter) {
    return 'Aisle $letter';
  }

  @override
  String get warehouseNoAisle => 'No aisle';

  @override
  String warehouseProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: '0 products',
    );
    return '$_temp0';
  }

  @override
  String get warehouseNewProduct => 'New product';

  @override
  String warehouseCardMeta(String sku) {
    return '$sku · Res: 0 units';
  }

  @override
  String warehouseCardCost(String cost) {
    return 'Cost $cost';
  }

  @override
  String get warehouseStockPhysical => 'Physical stock';

  @override
  String warehouseStockMinimum(int count, int minimum) {
    return '$count / min. $minimum units';
  }

  @override
  String get warehouseAddButton => '+ Warehouse';

  @override
  String get warehouseRegisterTitle => 'Register warehouse';

  @override
  String get warehouseNameHint => 'e.g. South Depot';

  @override
  String get warehouseSaveButton => 'Save warehouse';

  @override
  String get warehouseCreated => 'Warehouse created';

  @override
  String get warehouseErrorDuplicate =>
      'A warehouse with that name already exists';

  @override
  String get warehouseErrorInvalidName =>
      'Name must be between 1 and 80 characters';

  @override
  String get warehouseErrorForbidden =>
      'You do not have permission to create warehouses';

  @override
  String get warehouseErrorOffline =>
      'You need an internet connection to create a warehouse';

  @override
  String get warehouseErrorUnknown =>
      'Could not create the warehouse. Please try again.';

  @override
  String get warehouseStatSkusHint => 'In warehouse';

  @override
  String get transferTitle => 'Transfer stock';

  @override
  String transferOriginSubtitle(String name) {
    return 'Origin: $name';
  }

  @override
  String get transferScanTooltip => 'Scan barcode';

  @override
  String get transferSelectProduct => 'Choose product';

  @override
  String get transferChangeProduct => 'Change product';

  @override
  String get transferPickerTitle => 'Select product to transfer';

  @override
  String get transferPickerSearchHint => 'Search by name or SKU...';

  @override
  String get transferPickerEmpty => 'No results';

  @override
  String transferProductMetaUnit(String unit) {
    return 'Unit: $unit';
  }

  @override
  String transferAvailableInOrigin(String value) {
    return 'Available at origin: $value';
  }

  @override
  String get transferQuantityTitle => 'Quantity to transfer';

  @override
  String transferMax(String value) {
    return 'Max: $value';
  }

  @override
  String transferQuantityOf(String value) {
    return '/ $value';
  }

  @override
  String get transferQtyMax => 'Max';

  @override
  String get transferOriginLabel => 'Origin location';

  @override
  String get transferDestinationLabel => 'Destination location';

  @override
  String transferCurrentStock(String value) {
    return 'Current stock: $value';
  }

  @override
  String transferLocationWithRack(String name, String rack) {
    return '$name (Aisle $rack)';
  }

  @override
  String get transferNoteLabel => 'Note (optional)';

  @override
  String get transferNoteHint => 'e.g. Shelf restock / urgent order';

  @override
  String get transferCancel => 'Cancel';

  @override
  String get transferConfirm => 'Confirm transfer';

  @override
  String get transferSuccess => 'Transfer recorded';

  @override
  String get transferScanNotFound => 'No product found for that code.';

  @override
  String get transferNoProducts => 'No products available.';

  @override
  String get transferNeedTwoLocations =>
      'You need at least two locations to transfer.';

  @override
  String get transferNoReason => 'No reason is available for this transfer.';

  @override
  String get transferStockError => 'Could not load product stock.';

  @override
  String get transferExpiredTitle => 'Confirm transfer with expired lots';

  @override
  String get transferExpiredMessage =>
      'This transfer includes expired lots. Do you want to continue?';

  @override
  String get transferExpiredConfirm => 'Confirm';

  @override
  String get transferErrorInsufficientStock =>
      'Insufficient stock at the origin location.';

  @override
  String get transferErrorSameLocation =>
      'Origin and destination must be different.';

  @override
  String get transferErrorTextRequired => 'Enter a note for this reason.';

  @override
  String get transferErrorInvalid => 'The transfer data is not valid.';

  @override
  String get transferErrorForbidden =>
      'You don\'t have permission to transfer stock.';

  @override
  String get transferErrorOffline =>
      'No connection. Check your internet and try again.';

  @override
  String get transferErrorUnknown =>
      'Could not record the transfer. Please try again.';
}
