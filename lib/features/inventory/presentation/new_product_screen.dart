import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_sync.dart';
import '../../company/data/company_repository.dart';
import '../data/product_payload.dart';
import '../data/product_photo.dart';
import '../data/product_repository.dart';
import 'advanced_tab.dart';
import 'barcode_scanner_sheet.dart';
import 'general_stock_tab.dart';
import 'photo_sheet.dart';
import 'prices_tab.dart';

enum _SaveMode { saveProduct, saveSameData, saveBlank }

class NewProductScreen extends ConsumerStatefulWidget {
  const NewProductScreen({
    super.key,
    required this.locationType,
    this.ubicacionId,
    this.role,
  });

  final String locationType;
  final String? ubicacionId;
  final String? role;

  @override
  ConsumerState<NewProductScreen> createState() => _NewProductScreenState();
}

class _NewProductScreenState extends ConsumerState<NewProductScreen> {
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _positionController = TextEditingController();
  final _costController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockMinController = TextEditingController();
  final _stockMaxController = TextEditingController();
  final _stockTargetController = TextEditingController();
  final _reorderPointController = TextEditingController();
  final _lotCodeController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _serialPrefixController = TextEditingController();
  final _storageReqController = TextEditingController();
  final _distRulesController = TextEditingController();
  final _techInfoController = TextEditingController();

  ProductFormData? _data;
  bool _loading = true;
  Object? _loadError;
  bool _saving = false;
  int _tabIndex = 0;
  String? _formError;
  String? _nameError;
  String? _skuError;
  String? _barcodeError;
  Uint8List? _photo;

  String? _empresaId;
  String? _categoryId;
  String? _subcategoryId;
  String? _supplierId;
  String _productType = 'fisico';
  String _unit = 'unidad';
  List<String> _barcodes = [];
  List<ProductCategory> _categories = [];
  List<ProductSupplier> _suppliers = [];
  List<String> _positions = [];
  late String _productId;
  late String _operationId;
  bool _generatingBarcode = false;

  List<PriceTierDraft> _tiers = [];
  List<QuickButtonDraft> _quickButtons = [];
  List<VariantDraft> _variants = [];
  bool _posAvailable = true;
  bool _salesEnabled = true;
  bool _allowNoStock = false;
  String _availability = 'disponible';
  bool _warehouseSalesEnabled = false;
  bool _useVariants = false;
  late String _variantAttr;
  bool _trackLot = false;
  bool _trackExpiry = false;
  bool _trackSerial = false;
  String _currency = 'BOB';
  String _tax = 'sin_impuesto';
  bool _active = true;

  bool get _isWarehouse => widget.locationType == 'almacen';

  bool get _isAdmin {
    final role = widget.role ?? _data?.rol ?? 'administrador';
    return role == 'administrador' || role == 'propietario';
  }

  bool get _canManagePrices => _isAdmin;

  bool get _canManageStatus => _isAdmin;

  @override
  void initState() {
    super.initState();
    _unit = _isWarehouse ? 'caja' : 'unidad';
    _variantAttr = _isWarehouse ? 'presentacion' : 'talla';
    _productId = newUuidV4();
    _operationId = newUuidV4();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _brandController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _positionController.dispose();
    _costController.dispose();
    _priceController.dispose();
    _stockMinController.dispose();
    _stockMaxController.dispose();
    _stockTargetController.dispose();
    _reorderPointController.dispose();
    _lotCodeController.dispose();
    _expiryDateController.dispose();
    _serialPrefixController.dispose();
    _storageReqController.dispose();
    _distRulesController.dispose();
    _techInfoController.dispose();
    for (final tier in _tiers) {
      tier.dispose();
    }
    for (final button in _quickButtons) {
      button.dispose();
    }
    for (final variant in _variants) {
      variant.dispose();
    }
    super.dispose();
  }

  Future<void> _load({bool showLoading = false}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final data = await ref
          .read(productRepositoryProvider)
          .loadFormData(
            tipoUbicacion: widget.locationType,
            ubicacionId: widget.ubicacionId,
          );
      if (!mounted) return;
      setState(() {
        _data = data;
        _empresaId = data.empresaId;
        _categories = List<ProductCategory>.from(data.categorias);
        _suppliers = List<ProductSupplier>.from(data.proveedores);
        _positions = List<String>.from(data.posiciones);
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error;
      });
    }
  }

  String _locationLabel(AppLocalizations l10n) {
    return _isWarehouse
        ? l10n.companyLocationWarehouse
        : l10n.companyLocationStore;
  }

  String _errorText(
    AppLocalizations l10n,
    Object error, {
    required bool saving,
  }) {
    if (error is ProductRepositoryException) {
      switch (error.kind) {
        case ProductErrorKind.duplicate:
          return l10n.productErrorDuplicate;
        case ProductErrorKind.forbidden:
          return l10n.productErrorForbidden;
        case ProductErrorKind.offline:
          return l10n.productErrorOffline;
        case ProductErrorKind.unknown:
          return saving
              ? l10n.productErrorGeneric
              : l10n.productLoadError;
      }
    }
    final lower = error.toString().toLowerCase();
    if (lower.contains('offline') ||
        lower.contains('socket') ||
        lower.contains('connection') ||
        lower.contains('network') ||
        lower.contains('host lookup')) {
      return l10n.productErrorOffline;
    }
    return saving ? l10n.productErrorGeneric : l10n.productLoadError;
  }

  void _showComingSoon() {
    _showSnackMessage(AppLocalizations.of(context).navComingSoon);
  }

  Future<void> _pickPhoto() async {
    final action = await showProductPhotoSheet(
      context,
      hasPhoto: _photo != null,
    );
    if (action == null || !mounted) return;
    if (action == ProductPhotoAction.remove) {
      setState(() => _photo = null);
      return;
    }
    final fromCamera = action == ProductPhotoAction.camera;
    Uint8List? bytes;
    try {
      bytes = await ref.read(photoPickerProvider)(fromCamera);
    } catch (_) {
      if (!mounted) return;
      _showSnackMessage(
        AppLocalizations.of(context).productPhotoPickError,
      );
      return;
    }
    if (!mounted) return;
    if (bytes == null) return;
    if (photoContentType(bytes) == null || bytes.length > maxPhotoBytes) {
      _showSnackMessage(AppLocalizations.of(context).productPhotoInvalid);
      return;
    }
    setState(() => _photo = bytes);
  }

  Future<void> _uploadPhotoToProducts({
    required String empresaId,
    required List<String> productIds,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final repository = ref.read(productRepositoryProvider);
    var pending = List<String>.from(productIds);
    while (pending.isNotEmpty) {
      final failed = <String>[];
      for (final productId in pending) {
        try {
          await repository.uploadPhoto(
            empresaId: empresaId,
            productId: productId,
            bytes: bytes,
            contentType: contentType,
          );
        } catch (_) {
          failed.add(productId);
        }
      }
      if (failed.isEmpty) return;
      if (!mounted) return;
      pending = failed;
      final l10n = AppLocalizations.of(context);
      final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text(l10n.productPhotoUploadTitle),
            content: Text(l10n.productPhotoUploadError),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.productPhotoSkip),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.productPhotoRetry),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (retry != true) return;
    }
  }

  Future<void> _scanBarcode() async {
    final code = await ref.read(barcodeScannerProvider)(context);
    if (code == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final duplicate = _barcodes.contains(code);
    setState(() {
      _barcodeController.text = code;
      _formError = null;
      _barcodeError = duplicate ? l10n.productBarcodeDuplicate : null;
    });
    if (!duplicate) {
      _showSnackMessage(l10n.productScannerDone(code));
    }
  }

  void _showSnackMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onNameChanged(String value) {
    setState(() {
      if (value.trim().isNotEmpty) {
        _nameError = null;
      }
    });
  }

  void _onSkuChanged(String value) {
    final upper = value.toUpperCase();
    if (upper != value) {
      _skuController.value = TextEditingValue(
        text: upper,
        selection: TextSelection.collapsed(offset: upper.length),
      );
    }
    setState(() {
      if (upper.trim().isNotEmpty) {
        _skuError = null;
      }
    });
  }

  void _generateSku() {
    var prefixSource = _isWarehouse ? 'ALM' : 'PRD';
    if (_categoryId != null) {
      for (final category in _categories) {
        if (category.id == _categoryId &&
            category.nombre.trim().isNotEmpty) {
          prefixSource = category.nombre.trim();
          break;
        }
      }
    }
    final upperPrefix = prefixSource.toUpperCase();
    final prefix = upperPrefix.length <= 3
        ? upperPrefix
        : upperPrefix.substring(0, 3);
    final rawName = _nameController.text
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();
    final namePart = rawName.isEmpty
        ? 'ITM'
        : (rawName.length <= 3 ? rawName : rawName.substring(0, 3));
    final suffix = 100 + Random().nextInt(899);
    final sku = '$prefix-$namePart-$suffix';
    setState(() {
      _skuController.text = sku;
      _skuError = null;
    });
  }

  Future<void> _generateBarcode() async {
    final empresaId = _empresaId;
    if (empresaId == null || _generatingBarcode) return;
    setState(() => _generatingBarcode = true);
    try {
      final code = await ref
          .read(productRepositoryProvider)
          .generateBarcode(empresaId: empresaId);
      if (!mounted) return;
      setState(() {
        _barcodeController.text = code;
        _barcodeError = null;
        _formError = null;
        _generatingBarcode = false;
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _generatingBarcode = false;
        _formError = _errorText(l10n, error, saving: true);
      });
    }
  }

  bool _isValidBarcode(String code) {
    return RegExp(r'^\d{8,14}$').hasMatch(code);
  }

  void _onBarcodeChanged() {
    if (_barcodeError != null) {
      setState(() => _barcodeError = null);
    }
  }

  void _addBarcode() {
    final l10n = AppLocalizations.of(context);
    final code = _barcodeController.text.trim();
    if (code.isEmpty) return;
    if (!_isValidBarcode(code)) {
      setState(() => _barcodeError = l10n.productBarcodeInvalid);
      return;
    }
    if (_barcodes.contains(code)) {
      setState(() => _barcodeError = l10n.productBarcodeDuplicate);
      return;
    }
    setState(() {
      _barcodes = [..._barcodes, code];
      _barcodeController.clear();
      _barcodeError = null;
      _formError = null;
    });
  }

  void _removeBarcode(int index) {
    setState(() {
      _barcodes = [..._barcodes]..removeAt(index);
      _barcodeError = null;
    });
  }

  void _onCategoryChanged(String? value) {
    setState(() {
      _categoryId = value;
      _subcategoryId = null;
    });
  }

  void _onSubcategoryChanged(String? value) {
    setState(() => _subcategoryId = value);
  }

  void _onSupplierChanged(String? value) {
    setState(() => _supplierId = value);
  }

  void _onTypeChanged(String value) {
    setState(() => _productType = value);
  }

  void _onUnitChanged(String value) {
    setState(() => _unit = value);
  }

  Future<void> _addCategory({required bool isSub}) async {
    final empresaId = _empresaId;
    if (empresaId == null) return;
    final l10n = AppLocalizations.of(context);
    if (isSub && _categoryId == null) {
      _showSnackMessage(l10n.productSelectCategoryFirst);
      return;
    }
    final controller = TextEditingController();
    String? dialogError;
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final dialogL10n = AppLocalizations.of(dialogContext);
            void submit() {
              final value = controller.text.trim();
              if (value.isEmpty) {
                setDialogState(() {
                  dialogError = dialogL10n.productCategoryNameRequired;
                });
                return;
              }
              Navigator.of(dialogContext).pop(value);
            }

            return AlertDialog(
              title: Text(
                isSub
                    ? dialogL10n.productNewSubcategoryTitle
                    : dialogL10n.productNewCategoryTitle,
              ),
              content: TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: dialogL10n.productCategoryNameLabel,
                  errorText: dialogError,
                ),
                onSubmitted: (_) => submit(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(dialogL10n.commonCancel),
                ),
                TextButton(
                  onPressed: submit,
                  child: Text(dialogL10n.commonSave),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;
    try {
      final created = await ref
          .read(productRepositoryProvider)
          .createCategory(
            empresaId: empresaId,
            nombre: name.trim(),
            categoriaPadreId: isSub ? _categoryId : null,
          );
      if (!mounted) return;
      setState(() {
        _categories = [..._categories, created];
        if (isSub) {
          _subcategoryId = created.id;
        } else {
          _categoryId = created.id;
          _subcategoryId = null;
        }
        _formError = null;
      });
    } catch (error) {
      if (!mounted) return;
      final currentL10n = AppLocalizations.of(context);
      setState(() {
        _formError = _errorText(currentL10n, error, saving: true);
      });
    }
  }

  void _onQuantityChanged() {
    setState(() {});
  }

  void _decrementQuantity() {
    final current = int.tryParse(_quantityController.text.trim()) ?? 0;
    final next = current > 0 ? current - 1 : 0;
    setState(() {
      _quantityController.text = '$next';
    });
  }

  void _incrementQuantity() {
    final current = int.tryParse(_quantityController.text.trim()) ?? 0;
    setState(() {
      _quantityController.text = '${current + 1}';
    });
  }

  static int? _parseScaled(String raw, int decimals) {
    var text = raw.trim();
    if (text.isEmpty) return null;
    text = text.replaceAll(',', '.');
    if (text.startsWith('+') || text.startsWith('-')) return null;
    final parts = text.split('.');
    if (parts.length > 2) return null;
    final wholeText = parts[0];
    final fractionText = parts.length == 2 ? parts[1] : '';
    if (wholeText.isEmpty && fractionText.isEmpty) return null;
    if (wholeText.isNotEmpty && !RegExp(r'^\d+$').hasMatch(wholeText)) {
      return null;
    }
    if (fractionText.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionText)) {
      return null;
    }
    if (fractionText.length > decimals) return null;
    final whole = wholeText.isEmpty ? 0 : int.tryParse(wholeText);
    if (whole == null) return null;
    final fraction = fractionText.isEmpty ? 0 : int.tryParse(fractionText);
    if (fraction == null) return null;
    var scale = 1;
    for (var i = 0; i < decimals; i++) {
      scale *= 10;
    }
    var fractionScale = 1;
    for (var i = fractionText.length; i < decimals; i++) {
      fractionScale *= 10;
    }
    return whole * scale + fraction * fractionScale;
  }

  int get _initialValuationCents {
    final cost = _parseScaled(_costController.text, 2);
    if (cost == null) return 0;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    if (quantity <= 0) return 0;
    return cost * quantity;
  }

  void _onPricingChanged() {
    setState(() {});
  }

  void _addTier() {
    setState(() {
      _tiers = [..._tiers, PriceTierDraft()];
      _formError = null;
    });
  }

  void _removeTier(int index) {
    if (index < 0 || index >= _tiers.length) return;
    final removed = _tiers[index];
    setState(() {
      _tiers = [..._tiers]..removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _addQuickButton() {
    setState(() {
      _quickButtons = [..._quickButtons, QuickButtonDraft()];
      _formError = null;
    });
  }

  void _removeQuickButton(int index) {
    if (index < 0 || index >= _quickButtons.length) return;
    final removed = _quickButtons[index];
    setState(() {
      _quickButtons = [..._quickButtons]..removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _onUseVariantsChanged(bool value) {
    setState(() {
      _useVariants = value;
      if (value && _variants.isEmpty) {
        _variants = [VariantDraft()];
      }
      _formError = null;
    });
  }

  void _addVariant() {
    setState(() {
      _variants = [..._variants, VariantDraft()];
      _formError = null;
    });
  }

  void _removeVariant(int index) {
    if (index < 0 || index >= _variants.length) return;
    final removed = _variants[index];
    setState(() {
      _variants = [..._variants]..removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  String? _validatePricingAndStock(AppLocalizations l10n) {
    if (_canManagePrices) {
      final costText = _costController.text.trim();
      if (costText.isNotEmpty && _parseScaled(costText, 2) == null) {
        return l10n.productCostInvalid;
      }
      final priceText = _priceController.text.trim();
      if (priceText.isNotEmpty && _parseScaled(priceText, 6) == null) {
        return l10n.productPriceInvalid;
      }
      if (_tiers.isNotEmpty) {
        if (priceText.isEmpty) {
          return l10n.productPriceRequiredForLevels;
        }
        final seenFrom = <int>{};
        for (final tier in _tiers) {
          final from = int.tryParse(tier.desdeController.text.trim());
          if (from == null || from < 2) {
            return l10n.productTierFromInvalid;
          }
          if (!seenFrom.add(from)) {
            return l10n.productTierFromDuplicate;
          }
          final price = _parseScaled(tier.precioController.text, 6);
          if (price == null) {
            return l10n.productTierPriceInvalid;
          }
        }
      }
    }
    if (_canManagePrices && _quickButtons.isNotEmpty) {
      final seenQuantities = <int>{};
      for (final button in _quickButtons) {
        final quantity = int.tryParse(button.cantidadController.text.trim());
        if (quantity == null || quantity <= 0) {
          return l10n.productQuickButtonQtyInvalid;
        }
        if (!seenQuantities.add(quantity)) {
          return l10n.productQuickButtonQtyDuplicate;
        }
      }
    }
    final stockControllers = <TextEditingController>[
      _stockMinController,
      if (_isWarehouse) _stockMaxController,
      if (_isWarehouse) _stockTargetController,
      if (_isWarehouse) _reorderPointController,
    ];
    for (final controller in stockControllers) {
      final text = controller.text.trim();
      if (text.isEmpty) continue;
      final value = int.tryParse(text);
      if (value == null || value < 0) {
        return l10n.productStockLevelInvalid;
      }
    }
    return null;
  }

  String? _validateAdvanced(AppLocalizations l10n) {
    if (!_useVariants) return null;
    for (final variant in _variants) {
      final stockText = variant.stockController.text.trim();
      if (stockText.isNotEmpty) {
        final stock = int.tryParse(stockText);
        if (stock == null || stock < 0) {
          return l10n.productVariantStockInvalid;
        }
      }
      if (_canManagePrices) {
        final priceText = variant.precioController.text.trim();
        if (priceText.isNotEmpty &&
            _parseScaled(priceText, _isWarehouse ? 2 : 6) == null) {
          return l10n.productVariantPriceInvalid;
        }
      }
    }
    return null;
  }

  bool _validateFields(AppLocalizations l10n) {
    final name = _nameController.text.trim();
    final sku = _skuController.text.trim();
    final inputCode = _barcodeController.text.trim();
    final quantityText = _quantityController.text.trim();
    final quantity = quantityText.isEmpty
        ? 0
        : int.tryParse(quantityText);
    String? nameError;
    String? skuError;
    String? barcodeError;
    if (name.isEmpty) nameError = l10n.productNameRequired;
    if (sku.isEmpty) skuError = l10n.productSkuRequired;
    if (inputCode.isNotEmpty && !_isValidBarcode(inputCode)) {
      barcodeError = l10n.productBarcodeInvalid;
    }
    final invalidQuantity = quantity == null || quantity < 0;
    if (nameError != null ||
        skuError != null ||
        barcodeError != null ||
        invalidQuantity) {
      setState(() {
        _nameError = nameError;
        _skuError = skuError;
        _barcodeError = barcodeError;
        _tabIndex = 0;
        if (invalidQuantity) {
          _formError = l10n.productStockInvalid;
        }
      });
      return false;
    }
    final pricingError = _validatePricingAndStock(l10n);
    if (pricingError != null) {
      setState(() {
        _nameError = null;
        _skuError = null;
        _barcodeError = null;
        _formError = pricingError;
        _tabIndex = 1;
      });
      return false;
    }
    final advancedError = _validateAdvanced(l10n);
    if (advancedError != null) {
      setState(() {
        _nameError = null;
        _skuError = null;
        _barcodeError = null;
        _formError = advancedError;
        _tabIndex = 2;
      });
      return false;
    }
    setState(() {
      _nameError = null;
      _skuError = null;
      _barcodeError = null;
      _formError = null;
    });
    return true;
  }

  List<Map<String, dynamic>> _buildPricesPayload() {
    final prices = <Map<String, dynamic>>[];
    final priceText = _priceController.text.trim();
    final salePriceEnabled = _isWarehouse ? _warehouseSalesEnabled : true;
    if (salePriceEnabled && priceText.isNotEmpty) {
      prices.add({
        'desde': 1,
        'precio_micros': _parseScaled(priceText, 6),
        'etiqueta': 'Precio venta normal',
      });
    }
    if (!_isWarehouse) {
      for (final tier in _tiers) {
        prices.add({
          'desde': int.parse(tier.desdeController.text.trim()),
          'precio_micros': _parseScaled(tier.precioController.text, 6),
          'etiqueta': tier.etiquetaController.text.trim(),
        });
      }
    }
    return prices;
  }

  List<Map<String, dynamic>> _buildQuickButtonsPayload() {
    return [
      for (final button in _quickButtons)
        {
          'cantidad': int.parse(button.cantidadController.text.trim()),
          if (button.etiquetaController.text.trim().isNotEmpty)
            'etiqueta': button.etiquetaController.text.trim(),
        },
    ];
  }

  List<Map<String, dynamic>> _buildVariantsPayload() {
    final result = <Map<String, dynamic>>[];
    for (final variant in _variants) {
      final map = <String, dynamic>{
        'nombre': variant.nombreController.text.trim(),
        'sku': variant.skuController.text.trim().toUpperCase(),
      };
      final stockText = variant.stockController.text.trim();
      if (stockText.isNotEmpty) {
        map['stock'] = int.tryParse(stockText);
      }
      if (_canManagePrices) {
        final priceText = variant.precioController.text.trim();
        if (priceText.isNotEmpty) {
          final parsed = _parseScaled(priceText, _isWarehouse ? 2 : 6);
          map[_isWarehouse ? 'costo_centavos' : 'precio_micros'] = parsed;
        }
      }
      result.add(map);
    }
    return result;
  }

  Future<void> _openSaveAnother() async {
    if (_saving || _data == null) return;
    final l10n = AppLocalizations.of(context);
    if (!_validateFields(l10n)) return;
    final mode = await showModalBottomSheet<_SaveMode>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _SaveAnotherSheet(),
    );
    if (mode == null || !mounted) return;
    await _save(mode);
  }

  Future<void> _save(_SaveMode mode) async {
    if (_saving || _data == null) return;
    final l10n = AppLocalizations.of(context);
    if (!_validateFields(l10n)) return;
    final name = _nameController.text.trim();
    final sku = _skuController.text.trim().toUpperCase();
    final inputCode = _barcodeController.text.trim();
    final codes = List<String>.from(_barcodes);
    if (inputCode.isNotEmpty && !codes.contains(inputCode)) {
      codes.add(inputCode);
    }
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final brand = _brandController.text.trim();
    final description = _descriptionController.text.trim();
    final position = _positionController.text.trim();
    final product = <String, dynamic>{
      'id': _productId,
      'nombre': name,
      'sku': sku,
      'unidad_medida': _unit,
      'tipo_producto': _productType,
      'cantidad': quantity,
    };
    if (codes.isNotEmpty) product['codigos'] = codes;
    if (_categoryId != null && _categoryId!.isNotEmpty) {
      product['categoria_id'] = _categoryId;
    }
    if (_subcategoryId != null && _subcategoryId!.isNotEmpty) {
      product['subcategoria_id'] = _subcategoryId;
    }
    if (_supplierId != null && _supplierId!.isNotEmpty) {
      product['proveedor_id'] = _supplierId;
    }
    if (brand.isNotEmpty) product['marca'] = brand;
    if (description.isNotEmpty) product['descripcion'] = description;
    if (position.isNotEmpty) product['posicion'] = position;

    if (_canManagePrices) {
      final costText = _costController.text.trim();
      if (costText.isNotEmpty) {
        product['costo_centavos'] = _parseScaled(costText, 2);
      }
      final prices = _buildPricesPayload();
      if (prices.isNotEmpty) product['precios'] = prices;
    }
    if (!_isWarehouse) {
      product['disponible_pos'] = _posAvailable;
      product['venta_habilitada'] = _salesEnabled;
      product['permite_sin_stock'] = _allowNoStock;
      product['disponibilidad'] = _availability;
    } else if (_canManagePrices) {
      product['venta_habilitada'] = _warehouseSalesEnabled;
    }
    final stockMinText = _stockMinController.text.trim();
    if (stockMinText.isNotEmpty) {
      product['stock_minimo'] = int.tryParse(stockMinText);
    }
    if (_isWarehouse) {
      final stockMaxText = _stockMaxController.text.trim();
      if (stockMaxText.isNotEmpty) {
        product['stock_maximo'] = int.tryParse(stockMaxText);
      }
      final stockTargetText = _stockTargetController.text.trim();
      if (stockTargetText.isNotEmpty) {
        product['stock_objetivo'] = int.tryParse(stockTargetText);
      }
      final reorderPointText = _reorderPointController.text.trim();
      if (reorderPointText.isNotEmpty) {
        product['punto_reposicion'] = int.tryParse(reorderPointText);
      }
    }
    if (_canManagePrices && _quickButtons.isNotEmpty) {
      product['botones_venta_rapida'] = _buildQuickButtonsPayload();
    }

    if (_useVariants && _variants.isNotEmpty) {
      product['variantes'] = _buildVariantsPayload();
      product['atributo_variante'] = _variantAttr;
    }
    if (_trackLot) {
      product['control_lote'] = true;
      final lotCode = _lotCodeController.text.trim();
      if (lotCode.isNotEmpty) product['lote_inicial'] = lotCode;
    }
    if (_trackExpiry) {
      product['control_vencimiento'] = true;
      final expiryDate = _expiryDateController.text.trim();
      if (expiryDate.isNotEmpty) {
        product['fecha_vencimiento'] = expiryDate;
      }
    }
    if (_trackSerial) {
      product['control_serie'] = true;
      final serialPrefix = _serialPrefixController.text.trim();
      if (serialPrefix.isNotEmpty) product['prefijo_serie'] = serialPrefix;
    }
    if (_isWarehouse) {
      final storageReq = _storageReqController.text.trim();
      if (storageReq.isNotEmpty) {
        product['requisitos_almacenamiento'] = storageReq;
      }
      final distRules = _distRulesController.text.trim();
      if (distRules.isNotEmpty) {
        product['reglas_distribucion'] = distRules;
      }
    }
    if (_canManagePrices) {
      product['moneda'] = _currency;
      product['impuesto'] = _tax;
    }
    final techInfo = _techInfoController.text.trim();
    if (techInfo.isNotEmpty) {
      product['informacion_tecnica'] = techInfo;
    }
    if (_canManageStatus) {
      product['activo'] = _active;
    }

    final photo = _photo;
    final empresaId = _data!.empresaId;
    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await ref.read(productRepositoryProvider).saveProduct(
        empresaId: empresaId,
        ubicacionId: _data!.ubicacionId,
        operacionId: _operationId,
        product: product,
      );
      if (!mounted) return;
      if (photo != null) {
        final contentType = photoContentType(photo);
        if (contentType != null) {
          final productIds = [
            for (final row in buildProductRows(product))
              row['id'] as String,
          ];
          await _uploadPhotoToProducts(
            empresaId: empresaId,
            productIds: productIds,
            bytes: photo,
            contentType: contentType,
          );
          if (!mounted) return;
        }
      }
      ref.invalidate(catalogSyncProvider);
      final currentL10n = AppLocalizations.of(context);
      _showSnackMessage(
        currentL10n.productSaved(_locationLabel(currentL10n)),
      );
      if (mode == _SaveMode.saveProduct) {
        setState(() => _saving = false);
        Navigator.of(context).maybePop();
        return;
      }
      setState(() {
        _saving = false;
        _productId = newUuidV4();
        _operationId = newUuidV4();
        _clearForm(blank: mode == _SaveMode.saveBlank);
      });
    } catch (error) {
      if (!mounted) return;
      final currentL10n = AppLocalizations.of(context);
      setState(() {
        _saving = false;
        _formError = _errorText(currentL10n, error, saving: true);
      });
    }
  }

  void _clearForm({required bool blank}) {
    _nameController.clear();
    _skuController.clear();
    _barcodeController.clear();
    _barcodes = [];
    _photo = null;
    _nameError = null;
    _skuError = null;
    _barcodeError = null;
    _formError = null;
    _tabIndex = 0;
    if (blank) {
      _categoryId = null;
      _subcategoryId = null;
      _supplierId = null;
      _brandController.clear();
      _descriptionController.clear();
      _productType = 'fisico';
      _unit = _isWarehouse ? 'caja' : 'unidad';
      _quantityController.text = '0';
      _positionController.clear();
      _costController.clear();
      _priceController.clear();
      _stockMinController.clear();
      _stockMaxController.clear();
      _stockTargetController.clear();
      _reorderPointController.clear();
      _lotCodeController.clear();
      _expiryDateController.clear();
      _serialPrefixController.clear();
      _storageReqController.clear();
      _distRulesController.clear();
      _techInfoController.clear();
      _posAvailable = true;
      _salesEnabled = true;
      _allowNoStock = false;
      _availability = 'disponible';
      _warehouseSalesEnabled = false;
      _useVariants = false;
      _variantAttr = _isWarehouse ? 'presentacion' : 'talla';
      _trackLot = false;
      _trackExpiry = false;
      _trackSerial = false;
      _currency = 'BOB';
      _tax = 'sin_impuesto';
      _active = true;
      final oldTiers = _tiers;
      _tiers = [];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final tier in oldTiers) {
          tier.dispose();
        }
      });
      final oldQuickButtons = _quickButtons;
      _quickButtons = [];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final button in oldQuickButtons) {
          button.dispose();
        }
      });
      final oldVariants = _variants;
      _variants = [];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final variant in oldVariants) {
          variant.dispose();
        }
      });
    } else {
      for (final variant in _variants) {
        variant.skuController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final status =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leading: IconButton(
          tooltip: l10n.commonBack,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.productNewTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.titleLarge?.copyWith(
                fontSize: 20,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _data == null
                  ? l10n.commonLoading
                  : l10n.productCatalogSubtitle(_data!.ubicacionNombre),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: cs.primary.withAlpha(0x1A),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isWarehouse ? Icons.warehouse : Icons.store,
                      size: 14,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _locationLabel(l10n),
                      style: tt.labelSmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(
        context,
        l10n,
        cs,
        tt,
        status,
      ),
      bottomNavigationBar: !_loading && _loadError == null && _data != null
          ? _buildFooter(l10n, cs, tt, status)
          : null,
    );
  }

  Widget _buildFooter(
    AppLocalizations l10n,
    ColorScheme cs,
    TextTheme tt,
    AppStatusColors status,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            TextButton.icon(
              key: const Key('saveAnotherButton'),
              onPressed: _saving ? null : _openSaveAnother,
              style: TextButton.styleFrom(
                backgroundColor: cs.primary.withAlpha(0x1F),
                foregroundColor: cs.primary,
                disabledBackgroundColor: cs.onSurface.withAlpha(0x0A),
                disabledForegroundColor: cs.onSurfaceVariant,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: tt.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l10n.productSaveAnotherButton),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                key: const Key('saveProductButton'),
                onPressed: _saving
                    ? null
                    : () => _save(_SaveMode.saveProduct),
                style: FilledButton.styleFrom(
                  backgroundColor: status.successLabelBackground,
                  foregroundColor: status.successLabelForeground,
                  disabledBackgroundColor:
                      status.successLabelBackground.withAlpha(0x66),
                  disabledForegroundColor:
                      status.successLabelForeground.withAlpha(0xB3),
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: tt.labelLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: _saving
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: status.successLabelForeground,
                        ),
                      )
                    : const Icon(Icons.check, size: 18),
                label: Text(
                  l10n.productSaveButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    TextTheme tt,
    AppStatusColors status,
  ) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      final message = _errorText(l10n, _loadError!, saving: false);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: status.error, size: 40),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: tt.bodyMedium,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _load(showLoading: true),
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (_data == null) {
      return const SizedBox.shrink();
    }
    final tabs = [
      l10n.productTabGeneralStock,
      _isWarehouse ? l10n.productTabCostControl : l10n.productTabPricesPos,
      l10n.productTabAdvanced,
    ];
    final requiredComplete =
        _nameController.text.trim().isNotEmpty &&
        _skuController.text.trim().isNotEmpty;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cs.onSurface.withAlpha(0x0D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('createNewMode'),
                        onTap: () {},
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.productCreateNew,
                            style: tt.labelSmall?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        key: const Key('addExistingMode'),
                        onTap: _showComingSoon,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          child: Text(
                            l10n.productAddExisting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var index = 0; index < tabs.length; index++) ...[
                    if (index > 0) const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        key: Key('tab_$index'),
                        onTap: () => setState(() => _tabIndex = index),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _tabIndex == index
                                ? cs.primary
                                : cs.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _tabIndex == index
                                  ? cs.primary
                                  : cs.outlineVariant,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  tabs[index],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.labelSmall?.copyWith(
                                    color: _tabIndex == index
                                        ? cs.onPrimary
                                        : cs.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _tabIndex == index
                                      ? cs.onPrimary
                                      : index == 0
                                      ? (requiredComplete
                                            ? status.success
                                            : status.error)
                                      : cs.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _tabIndex == 0
              ? GeneralStockTab(
                  locationName: _data!.ubicacionNombre,
                  isWarehouse: _isWarehouse,
                  nameController: _nameController,
                  skuController: _skuController,
                  barcodeController: _barcodeController,
                  brandController: _brandController,
                  descriptionController: _descriptionController,
                  quantityController: _quantityController,
                  positionController: _positionController,
                  nameError: _nameError,
                  skuError: _skuError,
                  barcodeError: _barcodeError,
                  productType: _productType,
                  unit: _unit,
                  categoryId: _categoryId,
                  subcategoryId: _subcategoryId,
                  supplierId: _supplierId,
                  barcodes: _barcodes,
                  categories: _categories,
                  suppliers: _suppliers,
                  positions: _positions,
                  photoBytes: _photo,
                  onNameChanged: _onNameChanged,
                  onSkuChanged: _onSkuChanged,
                  onGenerateSku: _generateSku,
                  onPhotoTap: _pickPhoto,
                  onCameraTap: _scanBarcode,
                  onGenerateBarcode: _generateBarcode,
                  onBarcodeChanged: _onBarcodeChanged,
                  onAddBarcode: _addBarcode,
                  onRemoveBarcode: _removeBarcode,
                  onCategoryChanged: _onCategoryChanged,
                  onSubcategoryChanged: _onSubcategoryChanged,
                  onSupplierChanged: _onSupplierChanged,
                  onTypeChanged: _onTypeChanged,
                  onUnitChanged: _onUnitChanged,
                  onAddCategory: () => _addCategory(isSub: false),
                  onAddSubcategory: () => _addCategory(isSub: true),
                  onQuantityChanged: _onQuantityChanged,
                  onDecrementQuantity: _decrementQuantity,
                  onIncrementQuantity: _incrementQuantity,
                )
              : _tabIndex == 1
              ? PricesTab(
                  isWarehouse: _isWarehouse,
                  canManagePrices: _canManagePrices,
                  costController: _costController,
                  priceController: _priceController,
                  onCostChanged: _onPricingChanged,
                  tiers: _tiers,
                  quickButtons: _quickButtons,
                  onAddTier: _addTier,
                  onRemoveTier: _removeTier,
                  onAddQuickButton: _addQuickButton,
                  onRemoveQuickButton: _removeQuickButton,
                  posAvailable: _posAvailable,
                  salesEnabled: _salesEnabled,
                  allowNoStock: _allowNoStock,
                  onPosAvailableChanged: (value) {
                    setState(() => _posAvailable = value);
                  },
                  onSalesEnabledChanged: (value) {
                    setState(() => _salesEnabled = value);
                  },
                  onAllowNoStockChanged: (value) {
                    setState(() => _allowNoStock = value);
                  },
                  stockMinController: _stockMinController,
                  availability: _availability,
                  onAvailabilityChanged: (value) {
                    setState(() => _availability = value);
                  },
                  stockMaxController: _stockMaxController,
                  stockTargetController: _stockTargetController,
                  reorderPointController: _reorderPointController,
                  warehouseSalesEnabled: _warehouseSalesEnabled,
                  onWarehouseSalesEnabledChanged: (value) {
                    setState(() => _warehouseSalesEnabled = value);
                  },
                  initialValuationCents: _initialValuationCents,
                )
              : AdvancedTab(
                  isWarehouse: _isWarehouse,
                  canManagePrices: _canManagePrices,
                  canManageStatus: _canManageStatus,
                  useVariants: _useVariants,
                  onUseVariantsChanged: _onUseVariantsChanged,
                  variantAttr: _variantAttr,
                  onVariantAttrChanged: (value) {
                    setState(() => _variantAttr = value);
                  },
                  variants: _variants,
                  onAddVariant: _addVariant,
                  onRemoveVariant: _removeVariant,
                  trackLot: _trackLot,
                  onTrackLotChanged: (value) {
                    setState(() => _trackLot = value);
                  },
                  lotController: _lotCodeController,
                  trackExpiry: _trackExpiry,
                  onTrackExpiryChanged: (value) {
                    setState(() => _trackExpiry = value);
                  },
                  expiryController: _expiryDateController,
                  trackSerial: _trackSerial,
                  onTrackSerialChanged: (value) {
                    setState(() => _trackSerial = value);
                  },
                  serialController: _serialPrefixController,
                  storageReqController: _storageReqController,
                  distRulesController: _distRulesController,
                  currency: _currency,
                  onCurrencyChanged: (value) {
                    setState(() => _currency = value);
                  },
                  tax: _tax,
                  onTaxChanged: (value) {
                    setState(() => _tax = value);
                  },
                  techInfoController: _techInfoController,
                  active: _active,
                  onActiveChanged: (value) {
                    setState(() => _active = value);
                  },
                ),
        ),
        if (_formError != null)
          Container(
            key: const Key('productErrorBanner'),
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: status.error.withAlpha(0x14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: status.error),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, size: 18, color: status.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formError!,
                    style: tt.bodySmall?.copyWith(
                      color: status.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SaveAnotherSheet extends StatelessWidget {
  const _SaveAnotherSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.productSaveAnotherTitle,
              textAlign: TextAlign.center,
              style: tt.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.productSaveAnotherSubtitle,
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            _SheetOption(
              key: const Key('saveSameDataOption'),
              icon: Icons.copy,
              title: l10n.productSaveSameData,
              subtitle: l10n.productSaveSameDataHint,
              highlighted: true,
              onTap: () => Navigator.of(context).pop(_SaveMode.saveSameData),
            ),
            const SizedBox(height: 10),
            _SheetOption(
              key: const Key('saveBlankOption'),
              icon: Icons.note_add_outlined,
              title: l10n.productSaveBlank,
              subtitle: l10n.productSaveBlankHint,
              highlighted: false,
              onTap: () => Navigator.of(context).pop(_SaveMode.saveBlank),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.highlighted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: highlighted
              ? cs.primary.withAlpha(0x1A)
              : cs.onSurface.withAlpha(0x08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlighted
                ? cs.primary.withAlpha(0x4D)
                : cs.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: highlighted
                    ? cs.primary
                    : cs.onSurface.withAlpha(0x14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: highlighted ? cs.onPrimary : cs.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: highlighted ? cs.primary : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
