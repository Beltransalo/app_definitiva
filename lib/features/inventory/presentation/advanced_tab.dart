import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

class VariantDraft {
  VariantDraft({
    String nombre = '',
    String sku = '',
    String precio = '',
    String stock = '',
  }) : nombreController = TextEditingController(text: nombre),
       skuController = TextEditingController(text: sku),
       precioController = TextEditingController(text: precio),
       stockController = TextEditingController(text: stock);

  final TextEditingController nombreController;
  final TextEditingController skuController;
  final TextEditingController precioController;
  final TextEditingController stockController;

  void dispose() {
    nombreController.dispose();
    skuController.dispose();
    precioController.dispose();
    stockController.dispose();
  }
}

class AdvancedTab extends StatelessWidget {
  const AdvancedTab({
    super.key,
    required this.isWarehouse,
    required this.canManagePrices,
    required this.canManageStatus,
    required this.useVariants,
    required this.onUseVariantsChanged,
    required this.variantAttr,
    required this.onVariantAttrChanged,
    required this.variants,
    required this.onAddVariant,
    required this.onRemoveVariant,
    required this.trackLot,
    required this.onTrackLotChanged,
    required this.lotController,
    required this.trackExpiry,
    required this.onTrackExpiryChanged,
    required this.expiryController,
    required this.trackSerial,
    required this.onTrackSerialChanged,
    required this.serialController,
    required this.storageReqController,
    required this.distRulesController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.tax,
    required this.onTaxChanged,
    required this.techInfoController,
    required this.active,
    required this.onActiveChanged,
  });

  final bool isWarehouse;
  final bool canManagePrices;
  final bool canManageStatus;
  final bool useVariants;
  final ValueChanged<bool> onUseVariantsChanged;
  final String variantAttr;
  final ValueChanged<String> onVariantAttrChanged;
  final List<VariantDraft> variants;
  final VoidCallback onAddVariant;
  final ValueChanged<int> onRemoveVariant;
  final bool trackLot;
  final ValueChanged<bool> onTrackLotChanged;
  final TextEditingController lotController;
  final bool trackExpiry;
  final ValueChanged<bool> onTrackExpiryChanged;
  final TextEditingController expiryController;
  final bool trackSerial;
  final ValueChanged<bool> onTrackSerialChanged;
  final TextEditingController serialController;
  final TextEditingController storageReqController;
  final TextEditingController distRulesController;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final String tax;
  final ValueChanged<String> onTaxChanged;
  final TextEditingController techInfoController;
  final bool active;
  final ValueChanged<bool> onActiveChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final status = theme.extension<AppStatusColors>() ?? AppStatusColors.light;
    final l10n = AppLocalizations.of(context);
    final attributeOptions = <String, String>{
      'presentacion': l10n.productAttrPresentation,
      'talla': l10n.productAttrSize,
      'color': l10n.productAttrColor,
      'modelo': l10n.productAttrModel,
      'material': l10n.productAttrMaterial,
    };

    return SingleChildScrollView(
      key: const Key('advancedTabScroll'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                            l10n.productVariantsTitle,
                            style: tt.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isWarehouse
                                ? l10n.productVariantsHintWarehouse
                                : l10n.productVariantsHintStore,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const Key('useVariantsSwitch'),
                      value: useVariants,
                      onChanged: onUseVariantsChanged,
                    ),
                  ],
                ),
                if (useVariants) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: const Key('variantAttrDropdown'),
                    value: variantAttr,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.productVariantAttrLabel,
                    ),
                    items: [
                      for (final entry in attributeOptions.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) onVariantAttrChanged(value);
                    },
                  ),
                  const SizedBox(height: 10),
                  for (var index = 0; index < variants.length; index++) ...[
                    if (index > 0) const SizedBox(height: 8),
                    _VariantCard(
                      index: index,
                      draft: variants[index],
                      isWarehouse: isWarehouse,
                      canManagePrices: canManagePrices,
                      l10n: l10n,
                      onRemove: () => onRemoveVariant(index),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextButton(
                    key: const Key('addVariantButton'),
                    onPressed: onAddVariant,
                    style: TextButton.styleFrom(
                      backgroundColor: cs.primary.withAlpha(0x1A),
                      foregroundColor: cs.primary,
                      minimumSize: const Size(0, 38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.productAddVariantButton),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.productTraceabilityTitle, style: tt.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _CheckChip(
                      label: l10n.productTrackLot,
                      value: trackLot,
                      onChanged: onTrackLotChanged,
                      checkboxKey: const Key('trackLotCheckbox'),
                    ),
                    _CheckChip(
                      label: l10n.productTrackExpiry,
                      value: trackExpiry,
                      onChanged: onTrackExpiryChanged,
                      checkboxKey: const Key('trackExpiryCheckbox'),
                    ),
                    _CheckChip(
                      label: l10n.productTrackSerial,
                      value: trackSerial,
                      onChanged: onTrackSerialChanged,
                      checkboxKey: const Key('trackSerialCheckbox'),
                    ),
                  ],
                ),
                if (trackLot) ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('lotCodeField'),
                    controller: lotController,
                    decoration: InputDecoration(
                      hintText: l10n.productLotCodeHint,
                    ),
                  ),
                ],
                if (trackExpiry) ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('expiryDateField'),
                    controller: expiryController,
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.productExpiryDateLabel,
                      hintText: l10n.productExpiryDateHint,
                    ),
                  ),
                ],
                if (trackSerial) ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('serialPrefixField'),
                    controller: serialController,
                    decoration: InputDecoration(
                      hintText: l10n.productSerialPrefixHint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWarehouse) ...[
                  TextField(
                    key: const Key('storageReqField'),
                    controller: storageReqController,
                    decoration: InputDecoration(
                      labelText: l10n.productStorageReqLabel,
                      hintText: l10n.productStorageReqHint,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('distRulesField'),
                    controller: distRulesController,
                    decoration: InputDecoration(
                      labelText: l10n.productDistRulesLabel,
                      hintText: l10n.productDistRulesHint,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (canManagePrices) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: const Key('currencyDropdown'),
                          value: currency,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.productCurrencyLabel,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'BOB',
                              child: Text(l10n.productCurrencyBob),
                            ),
                            DropdownMenuItem(
                              value: 'USD',
                              child: Text(l10n.productCurrencyUsd),
                            ),
                            DropdownMenuItem(
                              value: 'EUR',
                              child: Text(l10n.productCurrencyEur),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) onCurrencyChanged(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: const Key('taxDropdown'),
                          value: tax,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.productTaxLabel,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'sin_impuesto',
                              child: Text(l10n.productTaxNone),
                            ),
                            DropdownMenuItem(
                              value: 'iva_13',
                              child: Text(l10n.productTaxIva),
                            ),
                            DropdownMenuItem(
                              value: 'it_3',
                              child: Text(l10n.productTaxIt),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) onTaxChanged(value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  key: const Key('techInfoField'),
                  controller: techInfoController,
                  decoration: InputDecoration(
                    labelText: l10n.productTechInfoLabel,
                    hintText: l10n.productTechInfoHint,
                  ),
                ),
                if (canManageStatus) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.productStatusLabel,
                          style: tt.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: cs.onSurface.withAlpha(0x0D),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _StatusButton(
                              key: const Key('statusActiveButton'),
                              label: l10n.productStatusActive,
                              selected: active,
                              selectedColor: status.success,
                              onTap: () => onActiveChanged(true),
                            ),
                            _StatusButton(
                              key: const Key('statusInactiveButton'),
                              label: l10n.productStatusInactive,
                              selected: !active,
                              selectedColor: status.error,
                              onTap: () => onActiveChanged(false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    required this.index,
    required this.draft,
    required this.isWarehouse,
    required this.canManagePrices,
    required this.l10n,
    required this.onRemove,
  });

  final int index;
  final VariantDraft draft;
  final bool isWarehouse;
  final bool canManagePrices;
  final AppLocalizations l10n;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.onSurface.withAlpha(0x08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: Key('variantName_$index'),
                  controller: draft.nombreController,
                  decoration: InputDecoration(
                    hintText: isWarehouse
                        ? l10n.productVariantNameHintWarehouse
                        : l10n.productVariantNameHintStore,
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                key: Key('removeVariant_$index'),
                tooltip: l10n.productRemoveVariantTooltip,
                onPressed: onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
                iconSize: 18,
                color: cs.error,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: Key('variantSku_$index'),
                  controller: draft.skuController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: l10n.productVariantSkuHint,
                    isDense: true,
                  ),
                ),
              ),
              if (canManagePrices) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    key: Key('variantPrice_$index'),
                    controller: draft.precioController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      hintText: isWarehouse
                          ? l10n.productVariantCostHint
                          : l10n.productVariantPriceHint,
                      isDense: true,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  key: Key('variantStock_$index'),
                  controller: draft.stockController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.end,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: l10n.productVariantStockHint,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.checkboxKey,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key checkboxKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: cs.onSurface.withAlpha(0x08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              key: checkboxKey,
              value: value,
              onChanged: (next) => onChanged(next ?? false),
            ),
            Text(
              label,
              style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    super.key,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cs.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: cs.onSurface.withAlpha(0x1A),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: tt.labelSmall?.copyWith(
            color: selected ? selectedColor : cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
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
