
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_sync.dart';
import '../data/inventory_list.dart';
import '../data/transfer_repository.dart';
import 'barcode_scanner_sheet.dart';
import 'inventory_card.dart';

String _formatQuantityWithUnit(int quantity, String? unit) {
  final trimmed = unit?.trim();
  if (trimmed == null || trimmed.isEmpty) return '$quantity';
  return '$quantity $trimmed';
}

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, this.initialOrigenId});

  final String? initialOrigenId;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _qtyController = TextEditingController(text: '0');
  final _noteController = TextEditingController();

  TransferSetup? _setup;
  String? _origenId;
  String? _destinoId;
  InventoryItem? _producto;
  TransferProductStock? _stock;
  int _stockToken = 0;
  int _cantidad = 0;
  bool _saving = false;
  TransferRequest? _pendingRequest;
  String? _pendingSignature;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _ensureSetup(TransferSetup setup) {
    _setup = setup;
    final locations = setup.locations;
    final currentOrigin = _origenId;
    final originValid =
        currentOrigin != null && locations.any((loc) => loc.id == currentOrigin);
    String? origin = currentOrigin;
    if (!originValid) {
      final initial = widget.initialOrigenId;
      if (initial != null && locations.any((loc) => loc.id == initial)) {
        origin = initial;
      } else {
        origin = locations.isEmpty ? null : locations.first.id;
      }
    }
    final destValid = _destinoId != null &&
        _destinoId != origin &&
        locations.any((loc) => loc.id == _destinoId);
    final dest = destValid ? _destinoId : _firstOtherLocation(locations, origin);
    final originChanged = origin != _origenId;
    _origenId = origin;
    _destinoId = dest;
    if (originChanged && _producto != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadStock();
      });
    }
  }

  String? _firstOtherLocation(List<TransferLocation> locations, String? originId) {
    for (final location in locations) {
      if (location.id != originId) return location.id;
    }
    return null;
  }

  TransferReason? _resolveMotivo() {
    final setup = _setup;
    final origenId = _origenId;
    final destinoId = _destinoId;
    if (setup == null || origenId == null || destinoId == null) return null;
    TransferLocation? origen;
    TransferLocation? destino;
    for (final location in setup.locations) {
      if (location.id == origenId) origen = location;
      if (location.id == destinoId) destino = location;
    }
    if (origen == null || destino == null) return null;
    return suggestReason(
      setup.reasons,
      origenTipo: origen.tipo,
      destinoTipo: destino.tipo,
    );
  }

  int _available() {
    final stock = _stock;
    final origenId = _origenId;
    if (stock == null || origenId == null) return 0;
    final motivo = _resolveMotivo();
    return availableQuantity(
      stock,
      origenId,
      DateTime.now(),
      includeExpired: motivo != null && allowsExpired(motivo),
    );
  }

  void _setQuantityValue(int value) {
    final max = _available();
    final clamped = value < 0 ? 0 : (value > max ? max : value);
    _cantidad = clamped;
    final text = '$clamped';
    if (_qtyController.text != text) {
      _qtyController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  void _onQuantityChanged(String text) {
    final parsed = int.tryParse(text);
    setState(() {
      _setQuantityValue(parsed ?? 0);
    });
  }

  void _stepQuantity(int delta) {
    setState(() {
      _setQuantityValue(_cantidad + delta);
    });
  }

  Future<void> _loadStock() async {
    final producto = _producto;
    final origenId = _origenId;
    final token = ++_stockToken;
    if (producto == null || origenId == null) {
      if (mounted) {
        setState(() {
          _stock = null;
        });
      }
      return;
    }
    setState(() {
      _stock = null;
      _cantidad = 0;
      _qtyController.text = '0';
    });
    try {
      final result = await ref
          .read(transferRepositoryProvider)
          .loadProductStock(productoId: producto.id, origenId: origenId);
      if (!mounted || token != _stockToken) return;
      setState(() {
        _stock = result;
        _setQuantityValue(_cantidad);
      });
    } catch (_) {
      if (!mounted || token != _stockToken) return;
      setState(() {
        _stock = null;
      });
      _showMessage(AppLocalizations.of(context).transferStockError);
    }
  }

  void _selectProduct(InventoryItem item) {
    setState(() {
      _producto = item;
      _cantidad = 0;
      _qtyController.text = '0';
      _pendingRequest = null;
      _pendingSignature = null;
    });
    _loadStock();
  }

  void _selectOrigin(String id) {
    if (id == _origenId) return;
    final setup = _setup;
    var newDest = _destinoId;
    if (setup != null && (newDest == null || newDest == id)) {
      newDest = _firstOtherLocation(setup.locations, id);
    }
    setState(() {
      _origenId = id;
      _destinoId = newDest;
      _cantidad = 0;
      _qtyController.text = '0';
      _pendingRequest = null;
      _pendingSignature = null;
    });
    if (_producto != null) {
      _loadStock();
    }
  }

  void _selectDestination(String id) {
    if (id == _origenId) return;
    setState(() {
      _destinoId = id;
      _pendingRequest = null;
      _pendingSignature = null;
      _setQuantityValue(_cantidad);
    });
  }

  Future<void> _scanBarcode() async {
    final scanner = ref.read(barcodeScannerProvider);
    final code = await scanner(context);
    if (!mounted || code == null) return;
    final value = code.trim();
    if (value.isEmpty) return;
    final tienda = ref.read(inventoryListProvider('tienda')).asData?.value;
    final items = tienda?.items ?? const <InventoryItem>[];
    InventoryItem? match;
    for (final item in items) {
      if (item.codigoBarras == value ||
          item.sku == value ||
          item.codigos.contains(value)) {
        match = item;
        break;
      }
    }
    if (match == null) {
      _showMessage(AppLocalizations.of(context).transferScanNotFound);
      return;
    }
    _selectProduct(match);
  }

  Future<void> _openPicker(InventoryList? tienda, InventoryList? almacen) async {
    final items = tienda?.items ?? const <InventoryItem>[];
    final selected = await showModalBottomSheet<InventoryItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ProductPickerSheet(
        items: items,
        origenId: _origenId,
        tienda: tienda,
        almacen: almacen,
      ),
    );
    if (!mounted || selected == null) return;
    _selectProduct(selected);
  }

  Future<void> _confirm() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final setup = _setup;
    final producto = _producto;
    final stock = _stock;
    final origenId = _origenId;
    final destinoId = _destinoId;
    if (setup == null ||
        producto == null ||
        stock == null ||
        origenId == null ||
        destinoId == null ||
        _cantidad <= 0) {
      return;
    }
    final motivo = _resolveMotivo();
    if (motivo == null) {
      _showMessage(l10n.transferNoReason);
      return;
    }
    final today = DateTime.now();
    final note = _noteController.text.trim();
    final signature =
        '${producto.id}|$_cantidad|$origenId|$destinoId|$note|${motivo.id}';
    TransferRequest request;
    if (_pendingRequest != null && _pendingSignature == signature) {
      request = _pendingRequest!;
    } else {
      try {
        request = buildTransferRequest(
          productoId: producto.id,
          cantidad: _cantidad,
          stock: stock,
          motivo: motivo,
          origenId: origenId,
          destinoId: destinoId,
          textoLibre: note.isEmpty ? null : note,
          today: today,
        );
      } on TransferRepositoryException catch (error) {
        _showMessage(_errorMessage(l10n, error.kind));
        return;
      }
      _pendingRequest = request;
      _pendingSignature = signature;
    }
    if (includesExpired(request, today)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.transferExpiredTitle),
          content: Text(l10n.transferExpiredMessage),
          actions: [
            TextButton(
              key: const Key('transferExpiredCancelButton'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.transferCancel),
            ),
            FilledButton(
              key: const Key('transferExpiredConfirmButton'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.transferExpiredConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(transferRepositoryProvider).register(request);
    } on TransferRepositoryException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(_errorMessage(l10n, error.kind));
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(l10n.transferErrorUnknown);
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _pendingRequest = null;
      _pendingSignature = null;
      _cantidad = 0;
      _qtyController.text = '0';
      _noteController.clear();
    });
    _showMessage(l10n.transferSuccess);
    ref.invalidate(catalogSyncProvider);
    ref.invalidate(inventoryListProvider('tienda'));
    ref.invalidate(inventoryListProvider('almacen'));
    await _loadStock();
  }

  String _errorMessage(AppLocalizations l10n, TransferErrorKind kind) {
    switch (kind) {
      case TransferErrorKind.insufficientStock:
        return l10n.transferErrorInsufficientStock;
      case TransferErrorKind.sameLocation:
        return l10n.transferErrorSameLocation;
      case TransferErrorKind.textRequired:
        return l10n.transferErrorTextRequired;
      case TransferErrorKind.invalid:
        return l10n.transferErrorInvalid;
      case TransferErrorKind.forbidden:
        return l10n.transferErrorForbidden;
      case TransferErrorKind.offline:
        return l10n.transferErrorOffline;
      case TransferErrorKind.unknown:
        return l10n.transferErrorUnknown;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _originName(AppLocalizations l10n) {
    final setup = _setup;
    final origenId = _origenId;
    if (setup == null || origenId == null) return null;
    for (final location in setup.locations) {
      if (location.id == origenId) return location.nombre;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setupAsync = ref.watch(transferSetupProvider);
    final setup = setupAsync.asData?.value;
    if (setup != null) _ensureSetup(setup);
    final tienda = ref.watch(inventoryListProvider('tienda')).asData?.value;
    final almacen = ref.watch(inventoryListProvider('almacen')).asData?.value;
    final theme = Theme.of(context);
    final originName = _originName(l10n);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.transferTitle),
            if (originName != null && originName.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                l10n.transferOriginSubtitle(originName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            key: const Key('transferScanButton'),
            tooltip: l10n.transferScanTooltip,
            onPressed: _saving ? null : _scanBarcode,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: setupAsync.when(
        loading: () => const LoadingView(),
        error: (_, _) =>
            ErrorView(onRetry: () => ref.invalidate(transferSetupProvider)),
        data: (data) => _buildBody(
          context,
          data,
          l10n,
          theme,
          tienda,
          almacen,
        ),
      ),
      bottomNavigationBar: _buildFooter(l10n, theme, setup),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TransferSetup setup,
    AppLocalizations l10n,
    ThemeData theme,
    InventoryList? tienda,
    InventoryList? almacen,
  ) {
    final motivo = _resolveMotivo();
    final needTwo = setup.locations.length < 2;
    final disponible = _available();
    final unit = _producto?.unidadMedida;
    final destinations = [
      for (final location in setup.locations)
        if (location.id != _origenId) location,
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildProductCard(l10n, theme, disponible, tienda, almacen),
        const SizedBox(height: 12),
        _buildQuantityCard(l10n, theme, disponible, unit),
        const SizedBox(height: 12),
        _buildLocationCard(
          l10n,
          theme,
          setup,
          motivo,
          destinations,
          unit,
          needTwo,
        ),
      ],
    );
  }

  Widget _buildProductCard(
    AppLocalizations l10n,
    ThemeData theme,
    int disponible,
    InventoryList? tienda,
    InventoryList? almacen,
  ) {
    final colors = theme.colorScheme;
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;
    final producto = _producto;
    if (producto == null) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            key: const Key('transferSelectProductButton'),
            onPressed: _saving ? null : () => _openPicker(tienda, almacen),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(l10n.transferSelectProduct),
          ),
        ),
      );
    }
    final unit = producto.unidadMedida?.trim();
    final metaParts = <String>[];
    final category = producto.categoriaNombre?.trim();
    metaParts.add(
      category == null || category.isEmpty
          ? l10n.productNoCategory
          : category,
    );
    if (unit != null && unit.isNotEmpty) {
      metaParts.add(l10n.transferProductMetaUnit(unit));
    }
    final disponibleColor =
        disponible > 0 ? statusColors.success : statusColors.error;
    final sku = producto.sku?.trim();
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (sku != null && sku.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.onSurfaceVariant.withAlpha(0x14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      sku,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('transferChangeProduct'),
                  onPressed: _saving ? null : () => _openPicker(tienda, almacen),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.repeat, size: 16),
                  label: Text(l10n.transferChangeProduct),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductPhoto(fotoRuta: producto.fotoRuta),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        metaParts.join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.transferAvailableInOrigin(
                          _formatQuantityWithUnit(disponible, unit),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: disponibleColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityCard(
    AppLocalizations l10n,
    ThemeData theme,
    int disponible,
    String? unit,
  ) {
    final colors = theme.colorScheme;
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurfaceVariant,
      letterSpacing: 0.4,
    );
    final neutralBg = colors.onSurfaceVariant.withAlpha(0x14);
    final primaryBg = colors.primary.withAlpha(0x1A);
    final successBg = statusColors.success.withAlpha(0x24);
    final maxValue = _formatQuantityWithUnit(disponible, unit);

    Widget qtyButton(
      Key key,
      String label,
      Color background,
      Color foreground,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: TextButton(
            key: key,
            onPressed: _saving ? null : onTap,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: EdgeInsets.zero,
              backgroundColor: background,
              foregroundColor: foreground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.clip),
          ),
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.transferQuantityTitle.toUpperCase(),
                    style: labelStyle,
                  ),
                ),
                Text(
                  l10n.transferMax(maxValue),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.onSurfaceVariant.withAlpha(0x0D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 110,
                    child: TextField(
                      key: const Key('transferQuantityField'),
                      controller: _qtyController,
                      enabled: !_saving,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: _onQuantityChanged,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        counterText: '',
                      ),
                    ),
                  ),
                  Text(
                    l10n.transferQuantityOf(maxValue),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                qtyButton(
                  const Key('transferQty0'),
                  '0',
                  neutralBg,
                  colors.onSurface,
                  () => setState(() => _setQuantityValue(0)),
                ),
                qtyButton(
                  const Key('transferQtyMinus'),
                  '-1',
                  neutralBg,
                  colors.onSurface,
                  () => _stepQuantity(-1),
                ),
                qtyButton(
                  const Key('transferQtyPlus1'),
                  '+1',
                  primaryBg,
                  colors.primary,
                  () => _stepQuantity(1),
                ),
                qtyButton(
                  const Key('transferQtyPlus5'),
                  '+5',
                  primaryBg,
                  colors.primary,
                  () => _stepQuantity(5),
                ),
                qtyButton(
                  const Key('transferQtyPlus10'),
                  '+10',
                  primaryBg,
                  colors.primary,
                  () => _stepQuantity(10),
                ),
                qtyButton(
                  const Key('transferQtyMax'),
                  l10n.transferQtyMax,
                  successBg,
                  statusColors.success,
                  () => setState(() => _setQuantityValue(disponible)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _originLabel(
    AppLocalizations l10n,
    TransferLocation location,
    String? rack,
  ) {
    final value = rack?.trim();
    if (value == null || value.isEmpty) return location.nombre;
    return l10n.transferLocationWithRack(location.nombre, value);
  }

  Widget _messageBox(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(0x1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(0x55)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Widget _buildLocationCard(
    AppLocalizations l10n,
    ThemeData theme,
    TransferSetup setup,
    TransferReason? motivo,
    List<TransferLocation> destinations,
    String? unit,
    bool needTwo,
  ) {
    final colors = theme.colorScheme;
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurfaceVariant,
      letterSpacing: 0.4,
    );
    final stock = _stock;
    final rackByLocation = stock?.rackByLocation ?? const <String, String>{};
    final origenItems = [
      for (final location in setup.locations)
        DropdownMenuItem<String>(
          value: location.id,
          child: Text(
            _originLabel(l10n, location, rackByLocation[location.id]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
    final destinoStock =
        _destinoId == null ? 0 : (stock?.stockByLocation[_destinoId] ?? 0);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.transferOriginLabel.toUpperCase(), style: labelStyle),
            const SizedBox(height: 6),
            InputDecorator(
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const Key('transferOriginField'),
                  value: _origenId,
                  isExpanded: true,
                  items: origenItems,
                  onChanged: _saving || setup.locations.isEmpty
                      ? null
                      : (value) {
                          if (value != null) _selectOrigin(value);
                        },
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.transferDestinationLabel.toUpperCase(),
                    style: labelStyle,
                  ),
                ),
                if (_destinoId != null)
                  Text(
                    l10n.transferCurrentStock(
                      _formatQuantityWithUnit(destinoStock, unit),
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (var index = 0; index < destinations.length; index++) ...[
              _destinationTile(
                l10n,
                theme,
                destinations[index],
                destinations[index].id == _destinoId,
                stock?.stockByLocation[destinations[index].id] ?? 0,
                unit,
              ),
              if (index < destinations.length - 1) const SizedBox(height: 6),
            ],
            if (needTwo || motivo == null) ...[
              const SizedBox(height: 10),
              _messageBox(
                needTwo
                    ? l10n.transferNeedTwoLocations
                    : l10n.transferNoReason,
                needTwo ? statusColors.warning : statusColors.error,
              ),
            ],
            const SizedBox(height: 14),
            Text(l10n.transferNoteLabel.toUpperCase(), style: labelStyle),
            const SizedBox(height: 6),
            TextField(
              key: const Key('transferNoteField'),
              controller: _noteController,
              enabled: !_saving,
              maxLength: 500,
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                hintText: l10n.transferNoteHint,
                isDense: true,
                counterText: '',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destinationTile(
    AppLocalizations l10n,
    ThemeData theme,
    TransferLocation location,
    bool active,
    int stock,
    String? unit,
  ) {
    final colors = theme.colorScheme;
    return InkWell(
      key: ValueKey('transferDestination-${location.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: _saving ? null : () => _selectDestination(location.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: active
              ? colors.primary.withAlpha(0x1A)
              : colors.onSurfaceVariant.withAlpha(0x0D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              active ? Icons.check_circle : Icons.arrow_forward,
              size: 18,
              color: active ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                location.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: active ? colors.primary : colors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatQuantityWithUnit(stock, unit),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(
    AppLocalizations l10n,
    ThemeData theme,
    TransferSetup? setup,
  ) {
    final colors = theme.colorScheme;
    final canConfirm = !_saving &&
        _cantidad > 0 &&
        _producto != null &&
        _stock != null &&
        _origenId != null &&
        _destinoId != null &&
        (setup?.locations.length ?? 0) >= 2 &&
        _resolveMotivo() != null;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: [
            TextButton(
              key: const Key('transferCancelButton'),
              onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: colors.onSurfaceVariant.withAlpha(0x14),
                foregroundColor: colors.onSurface,
              ),
              child: Text(l10n.transferCancel),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                key: const Key('transferConfirmButton'),
                onPressed: canConfirm ? _confirm : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.check, size: 18),
                label: Text(
                  l10n.transferConfirm,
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
}

class _ProductPickerSheet extends StatefulWidget {
  const _ProductPickerSheet({
    required this.items,
    required this.origenId,
    required this.tienda,
    required this.almacen,
  });

  final List<InventoryItem> items;
  final String? origenId;
  final InventoryList? tienda;
  final InventoryList? almacen;

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int? _originQuantity(String itemId) {
    final origenId = widget.origenId;
    if (origenId == null) return null;
    InventoryList? list;
    if (widget.tienda?.ubicacionId == origenId) {
      list = widget.tienda;
    } else if (widget.almacen?.ubicacionId == origenId) {
      list = widget.almacen;
    }
    if (list == null) return null;
    for (final item in list.items) {
      if (item.id == itemId) return item.cantidad;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _query.trim().toLowerCase();
    final filtered = widget.items.where((item) {
      if (query.isEmpty) return true;
      final nombre = item.nombre.toLowerCase();
      final sku = item.sku?.toLowerCase() ?? '';
      return nombre.contains(query) || sku.contains(query);
    }).toList();
    final height = MediaQuery.sizeOf(context).height * 0.75;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.transferPickerTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('transferPickerSearch'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.transferPickerSearchHint,
                prefixIcon: const Icon(Icons.search, size: 18),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        l10n.transferPickerEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final quantity = _originQuantity(item.id);
                        final sku = item.sku?.trim();
                        return InkWell(
                          key: ValueKey('transferPickerItem-${item.id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(context).pop(item),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: colors.onSurfaceVariant.withAlpha(0x0D),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: colors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                ProductPhoto(fotoRuta: item.fotoRuta),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.nombre,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if (sku != null && sku.isNotEmpty)
                                        Text(
                                          sku,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (quantity != null) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatQuantityWithUnit(
                                      quantity,
                                      item.unidadMedida,
                                    ),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
