import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/product_repository.dart';

class GeneralStockTab extends StatelessWidget {
  const GeneralStockTab({
    super.key,
    required this.locationName,
    required this.isWarehouse,
    required this.nameController,
    required this.skuController,
    required this.barcodeController,
    required this.brandController,
    required this.descriptionController,
    required this.quantityController,
    required this.positionController,
    required this.nameError,
    required this.skuError,
    required this.barcodeError,
    required this.productType,
    required this.unit,
    required this.categoryId,
    required this.subcategoryId,
    required this.supplierId,
    required this.barcodes,
    required this.categories,
    required this.suppliers,
    required this.positions,
    required this.onNameChanged,
    required this.onSkuChanged,
    required this.onGenerateSku,
    required this.photoBytes,
    required this.onPhotoTap,
    required this.onCameraTap,
    required this.onGenerateBarcode,
    required this.onBarcodeChanged,
    required this.onAddBarcode,
    required this.onRemoveBarcode,
    required this.onCategoryChanged,
    required this.onSubcategoryChanged,
    required this.onSupplierChanged,
    required this.onTypeChanged,
    required this.onUnitChanged,
    required this.onAddCategory,
    required this.onAddSubcategory,
    required this.onQuantityChanged,
    required this.onDecrementQuantity,
    required this.onIncrementQuantity,
  });

  final String locationName;
  final bool isWarehouse;
  final TextEditingController nameController;
  final TextEditingController skuController;
  final TextEditingController barcodeController;
  final TextEditingController brandController;
  final TextEditingController descriptionController;
  final TextEditingController quantityController;
  final TextEditingController positionController;
  final String? nameError;
  final String? skuError;
  final String? barcodeError;
  final String productType;
  final String unit;
  final String? categoryId;
  final String? subcategoryId;
  final String? supplierId;
  final List<String> barcodes;
  final List<ProductCategory> categories;
  final List<ProductSupplier> suppliers;
  final List<String> positions;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onSkuChanged;
  final VoidCallback onGenerateSku;
  final Uint8List? photoBytes;
  final VoidCallback onPhotoTap;
  final VoidCallback onCameraTap;
  final VoidCallback onGenerateBarcode;
  final VoidCallback onBarcodeChanged;
  final VoidCallback onAddBarcode;
  final ValueChanged<int> onRemoveBarcode;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onSubcategoryChanged;
  final ValueChanged<String?> onSupplierChanged;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String> onUnitChanged;
  final VoidCallback onAddCategory;
  final VoidCallback onAddSubcategory;
  final VoidCallback onQuantityChanged;
  final VoidCallback onDecrementQuantity;
  final VoidCallback onIncrementQuantity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final status = theme.extension<AppStatusColors>() ?? AppStatusColors.light;
    final l10n = AppLocalizations.of(context);
    final topCategories = categories
        .where((category) => category.categoriaPadreId == null)
        .toList();
    final subcategories = categoryId == null
        ? const <ProductCategory>[]
        : categories
              .where((category) => category.categoriaPadreId == categoryId)
              .toList();
    final quantity = int.tryParse(quantityController.text.trim()) ?? 0;
    final isService = productType == 'servicio';

    return SingleChildScrollView(
      key: const Key('generalStockScroll'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.productIdentityTitle,
                        style: tt.titleSmall,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status.error.withAlpha(0x1F),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.productRequiredBadge,
                        style: tt.labelSmall?.copyWith(
                          color: status.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      key: const Key('photoBox'),
                      onTap: onPhotoTap,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: cs.onSurface.withAlpha(0x09),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cs.outline, width: 1.5),
                        ),
                        child: photoBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.memory(
                                      photoBytes!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                          Center(
                                            child: Icon(
                                              Icons.image_not_supported_outlined,
                                              color: cs.onSurfaceVariant,
                                              size: 22,
                                            ),
                                          ),
                                    ),
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 3,
                                          horizontal: 2,
                                        ),
                                        color: cs.inverseSurface.withAlpha(
                                          0xCC,
                                        ),
                                        child: Text(
                                          l10n.productPhotoChange,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: tt.labelSmall?.copyWith(
                                            color: cs.onInverseSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    color: cs.primary,
                                    size: 22,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.productPhotoAdd,
                                    style: tt.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          TextField(
                            key: const Key('productNameField'),
                            controller: nameController,
                            textCapitalization: TextCapitalization.words,
                            onChanged: onNameChanged,
                            decoration: InputDecoration(
                              labelText: l10n.productNameLabel,
                              errorText: nameError,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('productSkuField'),
                                  controller: skuController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  onChanged: onSkuChanged,
                                  style: AppTheme.tabularFigures.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.64,
                                    color: cs.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: l10n.productSkuLabel,
                                    errorText: skuError,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                key: const Key('autoSkuButton'),
                                onPressed: onGenerateSku,
                                style: TextButton.styleFrom(
                                  backgroundColor: cs.primary.withAlpha(0x1F),
                                  foregroundColor: cs.primary,
                                  minimumSize: const Size(0, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                ),
                                label: Text(l10n.productAuto),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: cs.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.productBarcodesLabel,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    if (barcodes.isNotEmpty)
                      Text(
                        l10n.productBarcodesAssociated(barcodes.length),
                        style: tt.labelSmall?.copyWith(color: cs.primary),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('barcodeField'),
                        controller: barcodeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => onBarcodeChanged(),
                        decoration: InputDecoration(
                          hintText: l10n.productBarcodeHint,
                          errorText: barcodeError,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    TextButton.icon(
                      key: const Key('cameraBarcodeButton'),
                      onPressed: onCameraTap,
                      style: TextButton.styleFrom(
                        backgroundColor: cs.primary.withAlpha(0x1F),
                        foregroundColor: cs.primary,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_scanner, size: 18),
                      label: Text(l10n.productCamera),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      key: const Key('generateBarcodeButton'),
                      tooltip: l10n.productGenerateBarcode,
                      onPressed: onGenerateBarcode,
                      style: IconButton.styleFrom(
                        backgroundColor: cs.onSurface.withAlpha(0x0A),
                        foregroundColor: cs.onSurface,
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.auto_fix_high, size: 20),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      key: const Key('addBarcodeButton'),
                      tooltip: l10n.productAddBarcode,
                      onPressed: onAddBarcode,
                      style: IconButton.styleFrom(
                        backgroundColor: cs.primary.withAlpha(0x1F),
                        foregroundColor: cs.primary,
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 20),
                    ),
                  ],
                ),
                if (barcodes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var index = 0; index < barcodes.length; index++)
                        Container(
                          padding: const EdgeInsets.only(left: 10, right: 2),
                          decoration: BoxDecoration(
                            color: cs.onSurface.withAlpha(0x0A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                barcodes[index],
                                style: AppTheme.tabularFigures.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                              Tooltip(
                                message: l10n.productRemoveBarcode,
                                child: IconButton(
                                  key: Key('removeBarcode_$index'),
                                  onPressed: () => onRemoveBarcode(index),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  iconSize: 16,
                                  color: status.error,
                                  icon: const Icon(Icons.close),
                                ),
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
          const SizedBox(height: 12),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('categoryDropdown'),
                        value: categoryId ?? '',
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.productCategoryLabel,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: '',
                            child: Text(
                              l10n.productNoCategory,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          for (final category in topCategories)
                            DropdownMenuItem(
                              value: category.id,
                              child: Text(
                                category.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => onCategoryChanged(
                          value == null || value.isEmpty ? null : value,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: const Key('categoryAddButton'),
                      tooltip: l10n.productAddCategoryTooltip,
                      onPressed: onAddCategory,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(Icons.add_circle_outline, color: cs.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('subcategoryDropdown'),
                        value: subcategoryId ?? '',
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.productSubcategoryLabel,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: '',
                            child: Text(
                              l10n.productNoSubcategory,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          for (final category in subcategories)
                            DropdownMenuItem(
                              value: category.id,
                              child: Text(
                                category.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => onSubcategoryChanged(
                          value == null || value.isEmpty ? null : value,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: const Key('subcategoryAddButton'),
                      tooltip: l10n.productAddSubcategoryTooltip,
                      onPressed: onAddSubcategory,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(Icons.add_circle_outline, color: cs.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: const Key('supplierDropdown'),
                  value: supplierId ?? '',
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.productSupplierLabel,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(
                        l10n.productNoSupplier,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final supplier in suppliers)
                      DropdownMenuItem(
                        value: supplier.id,
                        child: Text(
                          supplier.nombre,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => onSupplierChanged(
                    value == null || value.isEmpty ? null : value,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('brandField'),
                  controller: brandController,
                  decoration: InputDecoration(
                    labelText: l10n.productBrandLabel,
                    hintText: l10n.productBrandHint,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('typeDropdown'),
                        value: productType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.productTypeLabel,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'fisico',
                            child: Text(
                              l10n.productTypePhysical,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'materia_prima',
                            child: Text(
                              l10n.productTypeRawMaterial,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'consumible',
                            child: Text(
                              l10n.productTypeConsumable,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'servicio',
                            child: Text(
                              l10n.productTypeService,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) onTypeChanged(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('unitDropdown'),
                        value: unit,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.productUnitLabel,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'unidad',
                            child: Text(
                              l10n.productUnitUnit,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'caja',
                            child: Text(
                              l10n.productUnitBox,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'paquete',
                            child: Text(
                              l10n.productUnitPack,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'kg',
                            child: Text(
                              l10n.productUnitKg,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'litro',
                            child: Text(
                              l10n.productUnitLiter,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'metro',
                            child: Text(
                              l10n.productUnitMeter,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) onUnitChanged(value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('descriptionField'),
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.productDescriptionLabel,
                    hintText: l10n.productDescriptionHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            child: isService
                ? Text(
                    l10n.productServiceNoStock,
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isWarehouse ? Icons.warehouse : Icons.store,
                            size: 18,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.productStockTitle(locationName),
                              style: tt.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('positionField'),
                        controller: positionController,
                        decoration: InputDecoration(
                          labelText: l10n.productPositionLabel,
                          hintText: l10n.productPositionHint,
                          suffixIcon: positions.isEmpty
                              ? null
                              : PopupMenuButton<String>(
                                  tooltip: l10n.productChoosePosition,
                                  icon: const Icon(Icons.arrow_drop_down),
                                  onSelected: (value) {
                                    positionController.text = value;
                                  },
                                  itemBuilder: (context) => [
                                    for (final position in positions)
                                      PopupMenuItem(
                                        value: position,
                                        child: Text(position),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.productQuantityLabel,
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('quantityMinus'),
                            onPressed: quantity > 0
                                ? onDecrementQuantity
                                : null,
                            style: IconButton.styleFrom(
                              side: BorderSide(color: cs.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.remove),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 72,
                            child: TextField(
                              key: const Key('quantityField'),
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onChanged: (_) => onQuantityChanged(),
                              style: AppTheme.tabularFigures.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            key: const Key('quantityPlus'),
                            onPressed: onIncrementQuantity,
                            style: IconButton.styleFrom(
                              side: BorderSide(color: cs.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: cs.outlineVariant),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryTile(
                              label: l10n.productSummaryPhysical,
                              value: quantity,
                              background: cs.onSurface.withAlpha(0x08),
                              foreground: cs.onSurface,
                              labelColor: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _SummaryTile(
                              label: l10n.productSummaryReserve,
                              value: 0,
                              background: cs.onSurface.withAlpha(0x08),
                              foreground: status.warning,
                              labelColor: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _SummaryTile(
                              label: l10n.productSummaryCommitted,
                              value: 0,
                              background: cs.onSurface.withAlpha(0x08),
                              foreground: cs.onSurface,
                              labelColor: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _SummaryTile(
                              label: l10n.productSummaryAvailable,
                              value: quantity,
                              background: status.success.withAlpha(0x1A),
                              foreground: status.success,
                              labelColor: status.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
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

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.labelColor,
  });

  final String label;
  final int value;
  final Color background;
  final Color foreground;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tt.labelSmall?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$value',
            style: AppTheme.tabularFigures.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
