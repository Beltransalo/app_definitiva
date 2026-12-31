import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_sync.dart';
import '../../company/data/company_repository.dart';
import '../data/inventory_list.dart';
import 'barcode_scanner_sheet.dart';
import 'inventory_card.dart';
import 'inventory_table.dart';
import 'new_product_screen.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key, required this.membership});

  final Membership membership;

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();
  Timer? _fabTimer;
  bool _fabExtended = true;
  String _searchText = '';
  InventoryStatus? _statusFilter;
  String? _categoryFilter;
  bool _showTable = false;

  bool get _canCreateProducts {
    final role = widget.membership.role.toLowerCase();
    return role == 'administrador' || role == 'almacenero';
  }

  @override
  void initState() {
    super.initState();
    if (_canCreateProducts) {
      _fabTimer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;
        setState(() => _fabExtended = false);
      });
    }
  }

  @override
  void dispose() {
    _fabTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _collapseFab() {
    if (!_fabExtended) return;
    _fabTimer?.cancel();
    setState(() => _fabExtended = false);
  }

  void _showComingSoon() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.navComingSoon)));
  }

  void _openNewProduct(String locationType) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewProductScreen(locationType: locationType),
      ),
    );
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
    });
  }

  void _selectStatus(InventoryStatus status) {
    setState(() {
      _statusFilter = status;
      _categoryFilter = null;
    });
  }

  void _selectCategory(String id) {
    setState(() {
      _categoryFilter = id;
      _statusFilter = null;
    });
  }

  void _retry() {
    ref.invalidate(catalogSyncProvider);
    ref.invalidate(inventoryListProvider('tienda'));
  }

  Future<void> _refresh() async {
    ref.invalidate(catalogSyncProvider);
    ref.invalidate(inventoryListProvider('tienda'));
    try {
      await ref.read(inventoryListProvider('tienda').future);
    } catch (_) {
      // The provider exposes the error through its AsyncValue.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_canCreateProducts) {
      return EmptyView(
        icon: Icons.inventory_2_outlined,
        title: l10n.navInventory,
        message: l10n.navComingSoon,
      );
    }
    final inventoryAsync = ref.watch(inventoryListProvider('tienda'));
    final theme = Theme.of(context);
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    return Stack(
      children: [
        Positioned.fill(
          child: inventoryAsync.when(
            loading: () => const LoadingView(),
            error: (_, _) => ErrorView(onRetry: _retry),
            data: (inventory) => RefreshIndicator(
              onRefresh: _refresh,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification &&
                      notification.metrics.axis == Axis.vertical &&
                      notification.metrics.pixels > 0) {
                    _collapseFab();
                  }
                  return false;
                },
                child: _buildContent(
                  context,
                  inventory,
                  l10n,
                  theme,
                  statusColors,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: _buildFab(l10n, statusColors),
        ),
      ],
    );
  }

  Widget _buildFab(AppLocalizations l10n, AppStatusColors statusColors) {
    void onPressed() => _openNewProduct('tienda');
    final background = statusColors.successLabelBackground;
    final foreground = statusColors.successLabelForeground;
    if (_fabExtended) {
      return FloatingActionButton.extended(
        key: const Key('newProductFab'),
        onPressed: onPressed,
        tooltip: l10n.productNewTitle,
        backgroundColor: background,
        foregroundColor: foreground,
        icon: const Icon(Icons.add),
        label: Text(l10n.productNewTitle),
      );
    }
    return FloatingActionButton(
      key: const Key('newProductFab'),
      onPressed: onPressed,
      tooltip: l10n.productNewTitle,
      backgroundColor: background,
      foregroundColor: foreground,
      child: const Icon(Icons.add),
    );
  }

  Widget _buildContent(
    BuildContext context,
    InventoryList inventory,
    AppLocalizations l10n,
    ThemeData theme,
    AppStatusColors statusColors,
  ) {
    final items = filterInventory(
      inventory,
      texto: _searchText,
      estado: _statusFilter,
      categoriaId: _categoryFilter,
    );
    final total = inventory.items.length;
    final normalCount = inventory.items
        .where((item) => item.estado == InventoryStatus.normal)
        .length;
    final lowCount = inventory.items
        .where((item) => item.estado == InventoryStatus.bajo)
        .length;
    final outCount = inventory.items
        .where((item) => item.estado == InventoryStatus.agotado)
        .length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      children: [
        _buildStats(
          l10n,
          theme,
          statusColors,
          total: total,
          normalCount: normalCount,
          lowCount: lowCount,
          outCount: outCount,
        ),
        if (inventory.puedeVerCostos) ...[
          const SizedBox(height: 10),
          _buildFloorValue(l10n, theme, inventory),
        ],
        const SizedBox(height: 10),
        _buildQuickTools(l10n, theme),
        const SizedBox(height: 10),
        _buildSearchRow(l10n, theme),
        const SizedBox(height: 10),
        _buildFilterChips(inventory, l10n, theme),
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
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InventoryCard(
                key: ValueKey('inventoryCard-${item.id}'),
                item: item,
                canViewCosts: inventory.puedeVerCostos,
                currency: widget.membership.currency,
                onComingSoon: _showComingSoon,
              ),
            ),
      ],
    );
  }

  Widget _buildStats(
    AppLocalizations l10n,
    ThemeData theme,
    AppStatusColors statusColors, {
    required int total,
    required int normalCount,
    required int lowCount,
    required int outCount,
  }) {
    final colors = theme.colorScheme;
    final lowSelected =
        _statusFilter == InventoryStatus.bajo && _categoryFilter == null;
    final outSelected =
        _statusFilter == InventoryStatus.agotado && _categoryFilter == null;
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            key: const Key('stat-all'),
            label: l10n.inventoryFilterAll,
            value: '$total',
            hint: l10n.inventoryStatNormal(normalCount),
            selected: _statusFilter == null && _categoryFilter == null,
            selectedBackground: colors.primary,
            selectedForeground: colors.onPrimary,
            hintAccent: statusColors.success,
            onTap: _selectAll,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            key: const Key('stat-low'),
            label: l10n.inventoryFilterLowStock,
            value: '$lowCount',
            hint: l10n.inventoryStatLowHint,
            selected: lowSelected,
            selectedBackground: statusColors.warningLabelBackground,
            selectedForeground: statusColors.warningLabelForeground,
            valueAccent: statusColors.warning,
            onTap: () => _selectStatus(InventoryStatus.bajo),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            key: const Key('stat-out'),
            label: l10n.inventoryFilterOutOfStock,
            value: '$outCount',
            hint: l10n.inventoryStatOutHint,
            selected: outSelected,
            selectedBackground: statusColors.errorLabelBackground,
            selectedForeground: statusColors.errorLabelForeground,
            valueAccent: statusColors.error,
            onTap: () => _selectStatus(InventoryStatus.agotado),
          ),
        ),
      ],
    );
  }

  Widget _buildFloorValue(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryList inventory,
  ) {
    final colors = theme.colorScheme;
    final value = inventory.valorCostoCentavos;
    final valueText = value == null
        ? l10n.inventoryValueMissing
        : '${formatInventoryCents(value, widget.membership.currency)} '
              '${l10n.inventoryCostWord}';
    return Container(
      key: const Key('floorValueCard'),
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
              l10n.inventoryFloorValueLabel,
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

  Widget _buildQuickTools(AppLocalizations l10n, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _QuickToolButton(
            key: const Key('scanButton'),
            icon: Icons.qr_code_scanner,
            label: l10n.inventoryToolScan,
            onTap: _scanBarcode,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickToolButton(
            key: const Key('countButton'),
            icon: Icons.fact_check_outlined,
            label: l10n.inventoryToolCount,
            onTap: _showComingSoon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickToolButton(
            key: const Key('transferButton'),
            icon: Icons.swap_horiz,
            label: l10n.inventoryToolTransfer,
            onTap: _showComingSoon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickToolButton(
            key: const Key('historyButton'),
            icon: Icons.history,
            label: l10n.inventoryToolHistory,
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
              _ViewModeButton(
                key: const Key('viewCardsButton'),
                icon: Icons.grid_view,
                tooltip: l10n.inventoryViewCards,
                active: !_showTable,
                onTap: () => setState(() => _showTable = false),
              ),
              _ViewModeButton(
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

  Widget _buildFilterChips(
    InventoryList inventory,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final allSelected = _statusFilter == null && _categoryFilter == null;
    final lowSelected =
        _statusFilter == InventoryStatus.bajo && _categoryFilter == null;
    final outSelected =
        _statusFilter == InventoryStatus.agotado && _categoryFilter == null;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChipButton(
            key: const Key('chip-all'),
            label: l10n.inventoryFilterAll,
            selected: allSelected,
            onTap: _selectAll,
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            key: const Key('chip-low'),
            label: l10n.inventoryFilterLowStock,
            selected: lowSelected,
            onTap: () => _selectStatus(InventoryStatus.bajo),
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            key: const Key('chip-out'),
            label: l10n.inventoryFilterOutOfStock,
            selected: outSelected,
            onTap: () => _selectStatus(InventoryStatus.agotado),
          ),
          for (final category in inventory.categorias) ...[
            const SizedBox(width: 8),
            _FilterChipButton(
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
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.selected,
    required this.selectedBackground,
    required this.selectedForeground,
    required this.onTap,
    this.valueAccent,
    this.hintAccent,
  });

  final String label;
  final String value;
  final String hint;
  final bool selected;
  final Color selectedBackground;
  final Color selectedForeground;
  final VoidCallback onTap;
  final Color? valueAccent;
  final Color? hintAccent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = selected ? selectedBackground : colors.surface;
    final hintColor = selected
        ? selectedForeground.withAlpha(0xCC)
        : (hintAccent ?? colors.onSurfaceVariant);
    final valueColor = selected
        ? selectedForeground
        : (valueAccent ?? colors.onSurface);
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? selectedBackground : colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 84),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? selectedForeground.withAlpha(0xCC)
                        : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTheme.tabularFigures.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: hintColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickToolButton extends StatelessWidget {
  const _QuickToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: colors.primary),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewModeButton extends StatelessWidget {
  const _ViewModeButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              icon,
              size: 20,
              color: active ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = selected ? colors.primary : colors.surface;
    final foreground = selected ? colors.onPrimary : colors.onSurfaceVariant;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
