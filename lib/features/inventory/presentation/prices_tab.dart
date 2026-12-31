import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

class PriceTierDraft {
  PriceTierDraft({String etiqueta = '', String desde = '', String precio = ''})
    : etiquetaController = TextEditingController(text: etiqueta),
      desdeController = TextEditingController(text: desde),
      precioController = TextEditingController(text: precio);

  final TextEditingController etiquetaController;
  final TextEditingController desdeController;
  final TextEditingController precioController;

  void dispose() {
    etiquetaController.dispose();
    desdeController.dispose();
    precioController.dispose();
  }
}

class QuickButtonDraft {
  QuickButtonDraft({String etiqueta = '', String cantidad = ''})
    : etiquetaController = TextEditingController(text: etiqueta),
      cantidadController = TextEditingController(text: cantidad);

  final TextEditingController etiquetaController;
  final TextEditingController cantidadController;

  void dispose() {
    etiquetaController.dispose();
    cantidadController.dispose();
  }
}

class PricesTab extends StatelessWidget {
  const PricesTab({
    super.key,
    required this.isWarehouse,
    required this.canManagePrices,
    required this.costController,
    required this.priceController,
    required this.onCostChanged,
    required this.tiers,
    required this.quickButtons,
    required this.onAddTier,
    required this.onRemoveTier,
    required this.onAddQuickButton,
    required this.onRemoveQuickButton,
    required this.posAvailable,
    required this.salesEnabled,
    required this.allowNoStock,
    required this.onPosAvailableChanged,
    required this.onSalesEnabledChanged,
    required this.onAllowNoStockChanged,
    required this.stockMinController,
    required this.availability,
    required this.onAvailabilityChanged,
    required this.stockMaxController,
    required this.stockTargetController,
    required this.reorderPointController,
    required this.warehouseSalesEnabled,
    required this.onWarehouseSalesEnabledChanged,
    required this.initialValuationCents,
  });

  final bool isWarehouse;
  final bool canManagePrices;
  final TextEditingController costController;
  final TextEditingController priceController;
  final VoidCallback onCostChanged;
  final List<PriceTierDraft> tiers;
  final List<QuickButtonDraft> quickButtons;
  final VoidCallback onAddTier;
  final ValueChanged<int> onRemoveTier;
  final VoidCallback onAddQuickButton;
  final ValueChanged<int> onRemoveQuickButton;
  final bool posAvailable;
  final bool salesEnabled;
  final bool allowNoStock;
  final ValueChanged<bool> onPosAvailableChanged;
  final ValueChanged<bool> onSalesEnabledChanged;
  final ValueChanged<bool> onAllowNoStockChanged;
  final TextEditingController stockMinController;
  final String availability;
  final ValueChanged<String> onAvailabilityChanged;
  final TextEditingController stockMaxController;
  final TextEditingController stockTargetController;
  final TextEditingController reorderPointController;
  final bool warehouseSalesEnabled;
  final ValueChanged<bool> onWarehouseSalesEnabledChanged;
  final int initialValuationCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      key: const Key('pricesTabScroll'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isWarehouse) ..._buildStoreSections(cs, tt, l10n),
          if (isWarehouse) ..._buildWarehouseSections(cs, tt, l10n),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildStoreSections(
    ColorScheme cs,
    TextTheme tt,
    AppLocalizations l10n,
  ) {
    return [
      if (canManagePrices) ...[
        _TabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.productCostsPricesTitle,
                      style: tt.titleSmall,
                    ),
                  ),
                  _Badge(
                    label: l10n.productLocalBadge,
                    background: cs.primary.withAlpha(0x1F),
                    foreground: cs.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('costField'),
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      onChanged: (_) => onCostChanged(),
                      decoration: InputDecoration(
                        labelText: l10n.productCostLabel,
                        hintText: l10n.productAmountPlaceholder,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('priceField'),
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.productPriceLabel,
                        hintText: l10n.productAmountPlaceholder,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _TabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.productPriceTiersTitle,
                          style: tt.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.productPriceTiersHint,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('addTierButton'),
                    onPressed: onAddTier,
                    style: TextButton.styleFrom(
                      backgroundColor: cs.primary.withAlpha(0x1A),
                      foregroundColor: cs.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 36),
                    ),
                    child: Text(l10n.productAddTierButton),
                  ),
                ],
              ),
              if (tiers.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (var index = 0; index < tiers.length; index++) ...[
                  if (index > 0) const SizedBox(height: 8),
                  _PriceTierRow(
                    index: index,
                    draft: tiers[index],
                    l10n: l10n,
                    onRemove: () => onRemoveTier(index),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (canManagePrices) ...[
        _buildQuickButtonsCard(l10n, cs, tt),
        const SizedBox(height: 12),
      ],
      _TabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.productSalesConfigTitle, style: tt.titleSmall),
            const SizedBox(height: 10),
            _SwitchRow(
              key: const Key('posAvailableRow'),
              title: l10n.productPosAvailable,
              subtitle: l10n.productPosAvailableHint,
              value: posAvailable,
              onChanged: onPosAvailableChanged,
              switchKey: const Key('posAvailableSwitch'),
            ),
            const SizedBox(height: 8),
            _SwitchRow(
              key: const Key('salesEnabledRow'),
              title: l10n.productSalesEnabled,
              value: salesEnabled,
              onChanged: onSalesEnabledChanged,
              switchKey: const Key('salesEnabledSwitch'),
            ),
            const SizedBox(height: 8),
            _SwitchRow(
              key: const Key('allowNoStockRow'),
              title: l10n.productAllowNoStock,
              value: allowNoStock,
              onChanged: onAllowNoStockChanged,
              switchKey: const Key('allowNoStockSwitch'),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('stockMinField'),
                    controller: stockMinController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productMinStockAlertLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: const Key('availabilityDropdown'),
                    value: availability,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.productAvailabilityLabel,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'disponible',
                        child: Text(
                          l10n.productAvailabilityAvailable,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'bajo_pedido',
                        child: Text(
                          l10n.productAvailabilityBackorder,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'solo_exhibicion',
                        child: Text(
                          l10n.productAvailabilityDisplayOnly,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'pausado',
                        child: Text(
                          l10n.productAvailabilityPaused,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) onAvailabilityChanged(value);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildWarehouseSections(
    ColorScheme cs,
    TextTheme tt,
    AppLocalizations l10n,
  ) {
    return [
      if (canManagePrices) ...[
        _TabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.productWarehouseCostTitle,
                      style: tt.titleSmall,
                    ),
                  ),
                  _Badge(
                    label: l10n.productOptionalBadge,
                    background: cs.tertiary.withAlpha(0x1F),
                    foreground: cs.tertiary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('costField'),
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      onChanged: (_) => onCostChanged(),
                      decoration: InputDecoration(
                        labelText: l10n.productCostLabel,
                        hintText: l10n.productAmountPlaceholder,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.onSurface.withAlpha(0x08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.productInitialValuation,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.productBsValue(
                              _formatCents(initialValuationCents),
                            ),
                            key: const Key('initialValuationValue'),
                            style: AppTheme.tabularFigures.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      _TabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.productStockLevelsTitle, style: tt.titleSmall),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('stockMinField'),
                    controller: stockMinController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productStockMinLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('stockMaxField'),
                    controller: stockMaxController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productStockMaxLabel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('stockTargetField'),
                    controller: stockTargetController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productStockTargetLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('reorderPointField'),
                    controller: reorderPointController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productReorderPointLabel,
                    ),
                  ),
                ),
              ],
            ),
            if (canManagePrices) ...[
              const SizedBox(height: 12),
              _SwitchRow(
                key: const Key('warehouseSalesRow'),
                title: l10n.productEnableSalePrice,
                subtitle: l10n.productEnableSalePriceHint,
                value: warehouseSalesEnabled,
                onChanged: onWarehouseSalesEnabledChanged,
                switchKey: const Key('warehouseSalesSwitch'),
              ),
              if (warehouseSalesEnabled) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('priceField'),
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.productWarehousePriceLabel,
                    hintText: l10n.productAmountPlaceholder,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      if (canManagePrices) ...[
        const SizedBox(height: 12),
        _buildQuickButtonsCard(l10n, cs, tt),
      ],
    ];
  }

  Widget _buildQuickButtonsCard(
    AppLocalizations l10n,
    ColorScheme cs,
    TextTheme tt,
  ) {
    return _TabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.productQuickButtonsTitle,
                      style: tt.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.productQuickButtonsHint,
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('addQuickButtonButton'),
                onPressed: onAddQuickButton,
                style: TextButton.styleFrom(
                  backgroundColor: cs.primary.withAlpha(0x1A),
                  foregroundColor: cs.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 36),
                ),
                child: Text(l10n.productAddQuickButton),
              ),
            ],
          ),
          if (quickButtons.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (var index = 0; index < quickButtons.length; index++) ...[
              if (index > 0) const SizedBox(height: 8),
              _QuickButtonRow(
                index: index,
                draft: quickButtons[index],
                l10n: l10n,
                onRemove: () => onRemoveQuickButton(index),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _formatCents(int cents) {
    final abs = cents.abs();
    final whole = abs ~/ 100;
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '${cents < 0 ? '-' : ''}$whole.$fraction';
  }
}

class _PriceTierRow extends StatelessWidget {
  const _PriceTierRow({
    required this.index,
    required this.draft,
    required this.l10n,
    required this.onRemove,
  });

  final int index;
  final PriceTierDraft draft;
  final AppLocalizations l10n;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: cs.onSurface.withAlpha(0x08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: TextField(
              key: Key('tierLabel_$index'),
              controller: draft.etiquetaController,
              decoration: InputDecoration(
                hintText: l10n.productTierLabelHint,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('tierDesde_$index'),
              controller: draft.desdeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: l10n.productTierFromHint,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('tierPrice_$index'),
              controller: draft.precioController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.end,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                hintText: l10n.productTierPriceHint,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            key: Key('removeTier_$index'),
            tooltip: l10n.productRemoveTierTooltip,
            onPressed: onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
            iconSize: 18,
            color: cs.error,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _QuickButtonRow extends StatelessWidget {
  const _QuickButtonRow({
    required this.index,
    required this.draft,
    required this.l10n,
    required this.onRemove,
  });

  final int index;
  final QuickButtonDraft draft;
  final AppLocalizations l10n;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: cs.onSurface.withAlpha(0x08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: TextField(
              key: Key('quickButtonLabel_$index'),
              controller: draft.etiquetaController,
              decoration: InputDecoration(
                hintText: l10n.productQuickButtonLabelHint,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('quickButtonQty_$index'),
              controller: draft.cantidadController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: l10n.productQuickButtonQtyHint,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            key: Key('removeQuickButton_$index'),
            tooltip: l10n.productRemoveQuickButtonTooltip,
            onPressed: onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
            iconSize: 18,
            color: cs.error,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.switchKey,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key switchKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cs.onSurface.withAlpha(0x08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: tt.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TabCard extends StatelessWidget {
  const _TabCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: child,
    );
  }
}
