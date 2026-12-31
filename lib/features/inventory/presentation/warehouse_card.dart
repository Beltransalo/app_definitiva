import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/inventory_list.dart';
import 'inventory_card.dart';

class WarehouseCard extends ConsumerWidget {
  const WarehouseCard({
    super.key,
    required this.item,
    required this.canViewCosts,
    required this.currency,
  });

  final InventoryItem item;
  final bool canViewCosts;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    final sku = item.sku?.trim() ?? '';
    final position = item.posicion?.trim() ?? '';
    int? priceMicros;
    for (final price in item.precios) {
      if (price.desde == 1) {
        priceMicros = price.precioMicros;
        break;
      }
    }
    final showCost = canViewCosts && item.costoCentavos != null;
    final denominator = math.max(item.stockMinimo * 3, 20);
    final ratio = (item.cantidad / denominator).clamp(0, 1).toDouble();
    final barColor = item.cantidad == 0
        ? statusColors.error
        : item.cantidad <= item.stockMinimo
        ? statusColors.warning
        : statusColors.success;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.navComingSoon)));
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductPhoto(fotoRuta: item.fotoRuta),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            if (position.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  position,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.warehouseCardMeta(
                            sku.isEmpty ? 'SKU' : sku,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        if (priceMicros != null || showCost) ...[
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            children: [
                              if (priceMicros != null)
                                Text(
                                  '${l10n.inventoryPriceLabel} '
                                  '${formatInventoryPriceMicros(priceMicros, currency)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (showCost)
                                Text(
                                  l10n.warehouseCardCost(
                                    formatInventoryCents(
                                      item.costoCentavos!,
                                      currency,
                                    ),
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.onSurfaceVariant.withAlpha(0x12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.warehouseStockPhysical,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.warehouseStockMinimum(
                            item.cantidad,
                            item.stockMinimo,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      color: barColor,
                      backgroundColor: colors.onSurfaceVariant.withAlpha(0x1F),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
