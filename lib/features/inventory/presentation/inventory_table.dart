import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/inventory_list.dart';
import '../data/product_photo_url.dart';
import 'inventory_card.dart';

class InventoryTable extends StatelessWidget {
  const InventoryTable({
    super.key,
    required this.items,
    required this.canViewCosts,
    required this.currency,
    required this.onComingSoon,
  });

  final List<InventoryItem> items;
  final bool canViewCosts;
  final String currency;
  final VoidCallback onComingSoon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    const skuWidth = 80.0;
    const binWidth = 55.0;
    const stockWidth = 55.0;
    const reservedWidth = 55.0;
    const costWidth = 85.0;
    const unitWidth = 85.0;
    const wholesaleWidth = 85.0;
    const volumeWidth = 85.0;
    final otherWidths =
        skuWidth +
        binWidth +
        stockWidth +
        reservedWidth +
        (canViewCosts ? costWidth : 0) +
        unitWidth +
        wholesaleWidth +
        volumeWidth;

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = otherWidths + 160;
        final tableWidth = constraints.maxWidth > minWidth
            ? constraints.maxWidth
            : minWidth;
        final productWidth = tableWidth - otherWidths - 2;

        return SingleChildScrollView(
          key: const Key('inventoryTableScroll'),
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _buildHeader(
                    theme,
                    colors,
                    l10n,
                    productWidth: productWidth,
                    skuWidth: skuWidth,
                    binWidth: binWidth,
                    stockWidth: stockWidth,
                    reservedWidth: reservedWidth,
                    costWidth: costWidth,
                    unitWidth: unitWidth,
                    wholesaleWidth: wholesaleWidth,
                    volumeWidth: volumeWidth,
                  ),
                  for (var i = 0; i < items.length; i++)
                    _buildRow(
                      theme,
                      colors,
                      statusColors,
                      l10n,
                      items[i],
                      isLast: i == items.length - 1,
                      productWidth: productWidth,
                      skuWidth: skuWidth,
                      binWidth: binWidth,
                      stockWidth: stockWidth,
                      reservedWidth: reservedWidth,
                      costWidth: costWidth,
                      unitWidth: unitWidth,
                      wholesaleWidth: wholesaleWidth,
                      volumeWidth: volumeWidth,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    ColorScheme colors,
    AppLocalizations l10n, {
    required double productWidth,
    required double skuWidth,
    required double binWidth,
    required double stockWidth,
    required double reservedWidth,
    required double costWidth,
    required double unitWidth,
    required double wholesaleWidth,
    required double volumeWidth,
  }) {
    final style = theme.textTheme.labelSmall?.copyWith(
      fontSize: 10,
      fontWeight: FontWeight.w700,
      color: colors.onSurfaceVariant,
    );

    Widget cell(String text, {TextAlign align = TextAlign.left}) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          text,
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: colors.onSurfaceVariant.withAlpha(0x12),
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: productWidth,
            child: cell(l10n.inventoryTableProduct),
          ),
          SizedBox(width: skuWidth, child: cell(l10n.inventoryTableSku)),
          SizedBox(
            width: binWidth,
            child: cell(l10n.inventoryTableBin, align: TextAlign.center),
          ),
          SizedBox(
            width: stockWidth,
            child: cell(l10n.inventoryTableStock, align: TextAlign.right),
          ),
          SizedBox(
            width: reservedWidth,
            child: cell(l10n.inventoryTableReserved, align: TextAlign.right),
          ),
          if (canViewCosts)
            SizedBox(
              width: costWidth,
              child: cell(l10n.inventoryTableCost, align: TextAlign.right),
            ),
          SizedBox(
            width: unitWidth,
            child: cell(l10n.inventoryTableUnit, align: TextAlign.right),
          ),
          SizedBox(
            width: wholesaleWidth,
            child: cell(l10n.inventoryTableWholesale, align: TextAlign.right),
          ),
          SizedBox(
            width: volumeWidth,
            child: cell(l10n.inventoryTableVolume, align: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    ThemeData theme,
    ColorScheme colors,
    AppStatusColors statusColors,
    AppLocalizations l10n,
    InventoryItem item, {
    required bool isLast,
    required double productWidth,
    required double skuWidth,
    required double binWidth,
    required double stockWidth,
    required double reservedWidth,
    required double costWidth,
    required double unitWidth,
    required double wholesaleWidth,
    required double volumeWidth,
  }) {
    late final Color stockColor;
    switch (item.estado) {
      case InventoryStatus.agotado:
        stockColor = statusColors.error;
        break;
      case InventoryStatus.bajo:
        stockColor = statusColors.warning;
        break;
      case InventoryStatus.normal:
        stockColor = statusColors.success;
        break;
    }

    final sku = item.sku?.trim();
    final position = item.posicion?.trim();
    final skuText = sku == null || sku.isEmpty
        ? l10n.inventoryValueMissing
        : sku;
    final binText = position == null || position.isEmpty
        ? l10n.inventoryValueMissing
        : position;
    final costText = item.costoCentavos == null
        ? l10n.inventoryValueMissing
        : formatInventoryCents(item.costoCentavos!, currency);

    var unitIndex = -1;
    for (var i = 0; i < item.precios.length; i++) {
      if (item.precios[i].desde == 1) {
        unitIndex = i;
        break;
      }
    }

    String priceText(int offset) {
      if (unitIndex < 0) return l10n.inventoryValueMissing;
      final index = unitIndex + offset;
      if (index < 0 || index >= item.precios.length) {
        return l10n.inventoryValueMissing;
      }
      final price = item.precios[index];
      if (price.precioMicros <= 0) return l10n.inventoryValueMissing;
      return formatInventoryPriceMicros(price.precioMicros, currency);
    }

    final baseStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: 11,
      color: colors.onSurfaceVariant,
    );
    final strongStyle = baseStyle?.copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
    final tabularStyle = baseStyle?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final strongTabularStyle = strongStyle?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget cell(
      Widget child, {
      TextAlign align = TextAlign.left,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Align(
          alignment: align == TextAlign.right
              ? Alignment.centerRight
              : align == TextAlign.center
              ? Alignment.center
              : Alignment.centerLeft,
          child: child,
        ),
      );
    }

    return Material(
      key: ValueKey('inventoryTableRow-${item.id}'),
      color: colors.surface,
      child: InkWell(
        onTap: onComingSoon,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: productWidth,
                child: cell(
                  Row(
                    children: [
                      _TablePhoto(fotoRuta: item.fotoRuta),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: skuWidth,
                child: cell(
                  Text(
                    skuText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tabularStyle,
                  ),
                ),
              ),
              SizedBox(
                width: binWidth,
                child: cell(
                  Text(
                    binText,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: strongStyle?.copyWith(fontSize: 11),
                  ),
                  align: TextAlign.center,
                ),
              ),
              SizedBox(
                width: stockWidth,
                child: cell(
                  Text(
                    '${item.cantidad}',
                    key: ValueKey('inventoryTableStock-${item.id}'),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: strongTabularStyle?.copyWith(color: stockColor),
                  ),
                  align: TextAlign.right,
                ),
              ),
              SizedBox(
                width: reservedWidth,
                child: cell(
                  Text(
                    '0',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tabularStyle,
                  ),
                  align: TextAlign.right,
                ),
              ),
              if (canViewCosts)
                SizedBox(
                  width: costWidth,
                  child: cell(
                    Text(
                      costText,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tabularStyle,
                    ),
                    align: TextAlign.right,
                  ),
                ),
              SizedBox(
                width: unitWidth,
                child: cell(
                  Text(
                    priceText(0),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: strongTabularStyle,
                  ),
                  align: TextAlign.right,
                ),
              ),
              SizedBox(
                width: wholesaleWidth,
                child: cell(
                  Text(
                    priceText(1),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tabularStyle,
                  ),
                  align: TextAlign.right,
                ),
              ),
              SizedBox(
                width: volumeWidth,
                child: cell(
                  Text(
                    priceText(2),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tabularStyle,
                  ),
                  align: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TablePhoto extends ConsumerWidget {
  const _TablePhoto({required this.fotoRuta});

  final String? fotoRuta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = fotoRuta?.trim();
    if (path == null || path.isEmpty) {
      return const _TablePhotoFallback();
    }
    final url = ref.watch(productPhotoUrlProvider(path));
    return url.when(
      data: (value) {
        if (value == null || value.isEmpty) {
          return const _TablePhotoFallback();
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Image.network(
              value,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _TablePhotoFallback(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return const _TablePhotoFallback();
              },
            ),
          ),
        );
      },
      loading: () => const _TablePhotoFallback(),
      error: (_, _) => const _TablePhotoFallback(),
    );
  }
}

class _TablePhotoFallback extends StatelessWidget {
  const _TablePhotoFallback();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: colors.onSurfaceVariant.withAlpha(0x14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        size: 16,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
