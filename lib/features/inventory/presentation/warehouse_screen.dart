import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_sync.dart';
import '../../company/data/company_repository.dart';
import '../data/inventory_list.dart';
import '../data/warehouse_repository.dart';
import 'barcode_scanner_sheet.dart';
import 'inventory_card.dart';
import 'inventory_table.dart';
import 'inventory_widgets.dart';
import 'new_product_screen.dart';
import 'transfer_screen.dart';
import 'warehouse_card.dart';

class WarehouseScreen extends ConsumerStatefulWidget {
  const WarehouseScreen({super.key, required this.membership});

  final Membership membership;

  @override
  ConsumerState<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends ConsumerState<WarehouseScreen> {
  final _searchController = TextEditingController();
  final _warehouseNameController = TextEditingController();
  String _searchText = '';
  InventoryStatus? _statusFilter;
  String? _categoryFilter;
  bool _restockOnly = false;
  bool _showTable = false;
  bool _showAddForm = false;
  bool _savingWarehouse = false;

  bool get _isAdmin =>
      widget.membership.role.toLowerCase() == 'administrador';

  @override
  void dispose() {
    _searchController.dispose();
    _warehouseNameController.dispose();
    super.dispose();
  }

  void _toggleAddWarehouse() {
    setState(() {
      _showAddForm = !_showAddForm;
      if (!_showAddForm) {
        _warehouseNameController.clear();
      }
    });
  }

  void _cancelAddWarehouse() {
    setState(() {
      _showAddForm = false;
      _warehouseNameController.clear();
    });
  }

  Future<void> _createWarehouse() async {
    if (_savingWarehouse) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _savingWarehouse = true);
    String? message;
    var created = false;
    try {
      final id = await ref
          .read(warehouseRepositoryProvider)
          .createWarehouse(nombre: _warehouseNameController.text);
      if (!mounted) return;
      ref.read(selectedWarehouseProvider.notifier).select(id);
      ref.invalidate(catalogSyncProvider);
      created = true;
      message = l10n.warehouseCreated;
    } on WarehouseRepositoryException catch (error) {
      if (!mounted) return;
      message = switch (error.kind) {
        WarehouseErrorKind.duplicate => l10n.warehouseErrorDuplicate,
        WarehouseErrorKind.invalidName => l10n.warehouseErrorInvalidName,
        WarehouseErrorKind.forbidden => l10n.warehouseErrorForbidden,
        WarehouseErrorKind.offline => l10n.warehouseErrorOffline,
        WarehouseErrorKind.unknown => l10n.warehouseErrorUnknown,
      };
    } catch (_) {
      if (!mounted) return;
      message = l10n.warehouseErrorUnknown;
    }
    if (!mounted) return;
    setState(() {
      _savingWarehouse = false;
      if (created) {
        _showAddForm = false;
        _warehouseNameController.clear();
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showComingSoon() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.navComingSoon)));
  }

  Future<void> _scanBarcode() async {
    final scanner = ref.read(barcodeScannerProvider);
    final code = await scanner(context);
    if (!mounted || code == null || code.trim().isEmpty) return;
    final value = code.trim();
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _searchText = value);
  }

  void _clearSearch() {
    _searchController.clear();
    if (_searchText.isNotEmpty) {
      setState(() => _searchText = '');
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchText = value);
  }

  void _selectAll() {
    setState(() {
      _statusFilter = null;
      _categoryFilter = null;
      _restockOnly = false;
    });
  }

  void _toggleRestock() {
    setState(() {
      _restockOnly = !_restockOnly;
      if (_restockOnly) {
        _statusFilter = null;
        _categoryFilter = null;
      }
    });
  }

  void _selectStatus(InventoryStatus status) {
    setState(() {
      _statusFilter = status;
      _categoryFilter = null;
      _restockOnly = false;
    });
  }

  void _selectCategory(String id) {
    setState(() {
      _categoryFilter = id;
      _statusFilter = null;
      _restockOnly = false;
    });
  }

  List<InventoryItem> _filtered(InventoryList inventory) {
    var items = filterInventory(
      inventory,
      texto: _searchText,
      estado: _statusFilter,
      categoriaId: _categoryFilter,
    );
    if (_restockOnly) {
      items = items
          .where((item) => item.estado != InventoryStatus.normal)
          .toList();
    }
    return items;
  }

  String _warehouseName(InventoryList inventory, AppLocalizations l10n) {
    for (final location in inventory.ubicaciones) {
      if (location.id == inventory.ubicacionId) {
        return location.nombre;
      }
    }
    return l10n.navWarehouse;
  }

  void _retry() {
    ref.invalidate(catalogSyncProvider);
    ref.invalidate(inventoryListProvider('almacen'));
  }

  Future<void> _refresh() async {
    ref.invalidate(catalogSyncProvider);
    ref.invalidate(inventoryListProvider('almacen'));
    try {
      await ref.read(inventoryListProvider('almacen').future);
    } catch (_) {
      // The provider exposes the error through its AsyncValue.
    }
  }

  void _openNewProduct(String? ubicacionId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewProductScreen(
          locationType: 'almacen',
          ubicacionId: ubicacionId,
        ),
      ),
    );
  }

  void _openTransfer(InventoryList inventory) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransferScreen(initialOrigenId: inventory.ubicacionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inventoryAsync = ref.watch(inventoryListProvider('almacen'));
    final inventory = inventoryAsync.asData?.value;
    final theme = Theme.of(context);
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        actions: [
          if (_isAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: TextButton.icon(
                key: const Key('addWarehouseButton'),
                onPressed: _savingWarehouse ? null : _toggleAddWarehouse,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.warehouse_outlined),
                label: Text(l10n.warehouseAddButton),
              ),
            ),
        ],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.navWarehouse),
            if (inventory != null) ...[
              const SizedBox(height: 2),
              Text(
                l10n.warehouseSubtitle(
                  _warehouseName(inventory, l10n),
                  _filtered(inventory).length,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      body: inventoryAsync.when(
        loading: () => const LoadingView(),
        error: (_, _) => ErrorView(onRetry: _retry),
        data: (inventory) => RefreshIndicator(
          onRefresh: _refresh,
          child: _buildContent(
            context,
            inventory,
            l10n,
            theme,
            statusColors,
          ),
        ),
      ),
      floatingActionButton: inventory == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('warehouseNewProductButton'),
              onPressed: () => _openNewProduct(inventory.ubicacionId),
              backgroundColor: statusColors.successLabelBackground,
              foregroundColor: statusColors.successLabelForeground,
              icon: const Icon(Icons.add),
              label: Text(l10n.warehouseNewProduct),
            ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    InventoryList inventory,
    AppLocalizations l10n,
    ThemeData theme,
    AppStatusColors statusColors,
  ) {
    final items = _filtered(inventory);
    final total = inventory.items.length;
    final stockTotal = inventory.items.fold<int>(
      0,
      (sum, item) => sum + item.cantidad,
    );
    final restockCount = inventory.items
        .where((item) => item.estado != InventoryStatus.normal)
        .length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      children: [
        if (_showAddForm) ...[
          _buildAddWarehouseForm(l10n, theme),
          const SizedBox(height: 10),
        ],
        if (inventory.ubicaciones.isNotEmpty) ...[
          _buildLocationPills(inventory),
          const SizedBox(height: 10),
        ],
        _buildStats(
          l10n,
          theme,
          statusColors,
          total: total,
          stockTotal: stockTotal,
          restockCount: restockCount,
        ),
        if (inventory.puedeVerCostos) ...[
          const SizedBox(height: 10),
          _buildInvestedCard(l10n, theme, inventory),
        ],
        const SizedBox(height: 10),
        _buildQuickTools(l10n, theme, inventory),
        const SizedBox(height: 10),
        _buildSearchRow(l10n, theme),
        const SizedBox(height: 10),
        _buildFilterChips(inventory, l10n),
        const SizedBox(height: 10),
        if (items.isEmpty)
          EmptyView(
            icon: Icons.search_off,
            title: l10n.inventoryEmptyTitle,
            message: l10n.inventoryEmptyMessage,
          )
        else if (_showTable)
          InventoryTable(
            key: const Key('inventoryTable'),
            items: items,
            canViewCosts: inventory.puedeVerCostos,
            currency: widget.membership.currency,
            onComingSoon: _showComingSoon,
          )
        else
          _buildCards(items, inventory, l10n, theme),
      ],
    );
  }

  Widget _buildAddWarehouseForm(AppLocalizations l10n, ThemeData theme) {
    final colors = theme.colorScheme;
    return Container(
      key: const Key('addWarehouseForm'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.warehouseRegisterTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('warehouseNameField'),
            controller: _warehouseNameController,
            enabled: !_savingWarehouse,
            maxLength: 80,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _createWarehouse(),
            decoration: InputDecoration(
              hintText: l10n.warehouseNameHint,
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const Key('cancelWarehouseButton'),
                onPressed: _savingWarehouse ? null : _cancelAddWarehouse,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                child: Text(l10n.commonCancel),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const Key('saveWarehouseButton'),
                onPressed: _savingWarehouse ? null : _createWarehouse,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                child: Text(l10n.warehouseSaveButton),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationPills(InventoryList inventory) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < inventory.ubicaciones.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            InventoryFilterChip(
              key: Key(
                'warehousePill-${inventory.ubicaciones[index].id}',
              ),
              label: inventory.ubicaciones[index].nombre,
              selected:
                  inventory.ubicaciones[index].id == inventory.ubicacionId,
              onTap: () => ref
                  .read(selectedWarehouseProvider.notifier)
                  .select(inventory.ubicaciones[index].id),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(
    AppLocalizations l10n,
    ThemeData theme,
    AppStatusColors statusColors, {
    required int total,
    required int stockTotal,
    required int restockCount,
  }) {
    final colors = theme.colorScheme;
    final allSelected =
        _statusFilter == null && _categoryFilter == null && !_restockOnly;
    return Row(
      children: [
        Expanded(
          child: StatCard(
            key: const Key('warehouseStatSkus'),
            label: l10n.warehouseStatSkus,
            value: '$total',
            hint: l10n.warehouseStatSkusHint,
            selected: allSelected,
            selectedBackground: colors.primary,
            selectedForeground: colors.onPrimary,
            onTap: _selectAll,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            key: const Key('warehouseStatStock'),
            label: l10n.warehouseStatStock,
            value: '$stockTotal',
            hint: l10n.warehouseStatStockHint,
            selected: false,
            selectedBackground: colors.primary,
            selectedForeground: colors.onPrimary,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            key: const Key('warehouseStatRestock'),
            label: l10n.warehouseStatRestock,
            value: '$restockCount',
            hint: l10n.warehouseStatRestockHint,
            selected: _restockOnly,
            selectedBackground: statusColors.warningLabelBackground,
            selectedForeground: statusColors.warningLabelForeground,
            valueAccent: statusColors.warning,
            onTap: _toggleRestock,
          ),
        ),
      ],
    );
  }

  Widget _buildInvestedCard(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryList inventory,
  ) {
    final colors = theme.colorScheme;
    final value = inventory.valorCostoCentavos;
    final valueText = value == null
        ? l10n.inventoryValueMissing
        : formatInventoryCents(value, widget.membership.currency);
    return Container(
      key: const Key('warehouseInvestedCard'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.onSurfaceVariant.withAlpha(0x12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.warehouseInvestedLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              valueText,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTools(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryList inventory,
  ) {
    return Row(
      children: [
        Expanded(
          child: QuickToolButton(
            key: const Key('scanButton'),
            icon: Icons.qr_code_scanner,
            label: l10n.inventoryToolScan,
            onTap: _scanBarcode,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickToolButton(
            key: const Key('historyButton'),
            icon: Icons.history,
            label: l10n.inventoryToolHistory,
            onTap: _showComingSoon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickToolButton(
            key: const Key('transferButton'),
            icon: Icons.swap_horiz,
            label: l10n.inventoryToolTransfer,
            onTap: () => _openTransfer(inventory),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickToolButton(
            key: const Key('countButton'),
            icon: Icons.fact_check_outlined,
            label: l10n.inventoryToolCount,
            onTap: _showComingSoon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickToolButton(
            key: const Key('exportButton'),
            icon: Icons.file_download_outlined,
            label: l10n.warehouseToolExport,
            onTap: _showComingSoon,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchRow(AppLocalizations l10n, ThemeData theme) {
    final colors = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('inventorySearchField'),
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.inventorySearchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchText.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('inventoryClearSearchButton'),
                      onPressed: _clearSearch,
                      tooltip: l10n.inventoryClearSearch,
                      icon: const Icon(Icons.close, size: 18),
                    ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: colors.onSurfaceVariant.withAlpha(0x14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ViewModeButton(
                key: const Key('viewCardsButton'),
                icon: Icons.grid_view,
                tooltip: l10n.inventoryViewCards,
                active: !_showTable,
                onTap: () => setState(() => _showTable = false),
              ),
              ViewModeButton(
                key: const Key('viewTableButton'),
                icon: Icons.table_chart_outlined,
                tooltip: l10n.inventoryViewTable,
                active: _showTable,
                onTap: () => setState(() => _showTable = true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(InventoryList inventory, AppLocalizations l10n) {
    final allSelected =
        _statusFilter == null && _categoryFilter == null && !_restockOnly;
    final lowSelected =
        _statusFilter == InventoryStatus.bajo && _categoryFilter == null;
    final outSelected =
        _statusFilter == InventoryStatus.agotado && _categoryFilter == null;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          InventoryFilterChip(
            key: const Key('chip-all'),
            label: l10n.inventoryFilterAll,
            selected: allSelected,
            onTap: _selectAll,
          ),
          const SizedBox(width: 8),
          InventoryFilterChip(
            key: const Key('chip-low'),
            label: l10n.inventoryFilterLowStock,
            selected: lowSelected,
            onTap: () => _selectStatus(InventoryStatus.bajo),
          ),
          const SizedBox(width: 8),
          InventoryFilterChip(
            key: const Key('chip-out'),
            label: l10n.inventoryFilterOutOfStock,
            selected: outSelected,
            onTap: () => _selectStatus(InventoryStatus.agotado),
          ),
          for (final category in inventory.categorias) ...[
            const SizedBox(width: 8),
            InventoryFilterChip(
              key: ValueKey('chip-category-${category.id}'),
              label: category.nombre,
              selected: _categoryFilter == category.id,
              onTap: () => _selectCategory(category.id),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCards(
    List<InventoryItem> items,
    InventoryList inventory,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final groups = groupByAisle(items);
    final children = <Widget>[];
    for (final entry in groups.entries) {
      final groupItems = entry.value;
      if (groupItems.isEmpty) continue;
      final title = entry.key == null
          ? l10n.warehouseNoAisle
          : l10n.warehouseAisleTitle(entry.key!);
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.warehouseProductCount(groupItems.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
      for (final item in groupItems) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WarehouseCard(
              key: ValueKey('warehouseCard-${item.id}'),
              item: item,
              canViewCosts: inventory.puedeVerCostos,
              currency: widget.membership.currency,
            ),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
