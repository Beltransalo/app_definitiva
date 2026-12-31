import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/inventory_list.dart';
import '../data/product_photo_url.dart';

String inventoryCurrencySymbol(String currency) {
  return currency.toUpperCase() == 'BOB' ? 'Bs.' : currency;
}

String formatInventoryCents(int cents, String currency) {
  final symbol = inventoryCurrencySymbol(currency);
  final absolute = cents.abs();
  final whole = absolute ~/ 100;
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  final sign = cents < 0 ? '-' : '';
  return '$sign$symbol $whole.$fraction';
}

String formatInventoryPriceMicros(int micros, String currency) {
  final cents = (micros / 10000).round();
  return formatInventoryCents(cents, currency);
}

String _statusLabel(AppLocalizations l10n, InventoryStatus status) {
  switch (status) {
    case InventoryStatus.agotado:
      return l10n.inventoryStatusOut;
    case InventoryStatus.bajo:
      return l10n.inventoryStatusLow;
    case InventoryStatus.normal:
      return l10n.inventoryStatusNormal;
  }
}

class InventoryCard extends ConsumerWidget {
  const InventoryCard({
    super.key,
    required this.item,
    required this.canViewCosts,
    required this.currency,
    required this.onComingSoon,
  });

  final InventoryItem item;
  final bool canViewCosts;
  final String currency;
  final VoidCallback onComingSoon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final statusColors =
        theme.extension<AppStatusColors>() ?? AppStatusColors.light;

    late final Color statusBackground;
    late final Color statusForeground;
    late final Color statusText;
    switch (item.estado) {
      case InventoryStatus.agotado:
        statusBackground = statusColors.errorLabelBackground;
        statusForeground = statusColors.errorLabelForeground;
        statusText = statusColors.error;
        break;
      case InventoryStatus.bajo:
        statusBackground = statusColors.warningLabelBackground;
        statusForeground = statusColors.warningLabelForeground;
        statusText = statusColors.warning;
        break;
      case InventoryStatus.normal:
        statusBackground = statusColors.successLabelBackground;
        statusForeground = statusColors.successLabelForeground;
        statusText = statusColors.success;
        break;
    }

    final metaParts = <String>[];
    final sku = item.sku?.trim();
    if (sku != null && sku.isNotEmpty) {
      metaParts.add(sku);
    }
    final position = item.posicion?.trim();
    if (position != null && position.isNotEmpty) {
      metaParts.add(l10n.inventoryBinLabel(position));
    }
    final meta = metaParts.join(' • ');

    int? priceMicros;
    for (final price in item.precios) {
      if (price.desde == 1) {
        priceMicros = price.precioMicros;
        break;
      }
    }
    final priceText = priceMicros == null
        ? l10n.inventoryNoPrice
        : formatInventoryPriceMicros(priceMicros, currency);
    final costText = item.costoCentavos == null
        ? l10n.inventoryValueMissing
        : formatInventoryCents(item.costoCentavos!, currency);

    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 12,
      color: colors.onSurface,
    );
    final neutralButtonBackground = colors.onSurfaceVariant.withAlpha(0x14);
    final primaryButtonBackground = colors.primary.withAlpha(0x1A);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onComingSoon,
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
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _statusLabel(l10n, item.estado),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: statusForeground,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (meta.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.inventoryPriceLabel, style: labelStyle),
                          const SizedBox(height: 2),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            runSpacing: 2,
                            children: [
                              Text(priceText, style: valueStyle),
                              if (canViewCosts)
                                Text(
                                  l10n.inventoryCostSeparator(costText),
                                  style: valueStyle?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.inventoryStockLabel,
                            textAlign: TextAlign.end,
                            style: labelStyle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.inventoryStockValue(item.cantidad, 0),
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: valueStyle?.copyWith(color: statusText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CardActionButton(
                      icon: Icons.receipt_long_outlined,
                      label: l10n.inventoryKardex,
                      foreground: colors.onSurfaceVariant,
                      background: neutralButtonBackground,
                      onPressed: onComingSoon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CardActionButton(
                      icon: Icons.edit_outlined,
                      label: l10n.inventoryEdit,
                      foreground: colors.onSurface,
                      background: neutralButtonBackground,
                      onPressed: onComingSoon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CardActionButton(
                      icon: Icons.tune,
                      label: l10n.inventoryAdjust,
                      foreground: colors.primary,
                      background: primaryButtonBackground,
                      onPressed: onComingSoon,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductPhoto extends ConsumerWidget {
  const ProductPhoto({super.key, required this.fotoRuta});

  final String? fotoRuta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = fotoRuta?.trim();
    if (path == null || path.isEmpty) {
      return const _PhotoFallback();
    }
    final url = ref.watch(productPhotoUrlProvider(path));
    return url.when(
      data: (value) {
        if (value == null || value.isEmpty) {
          return const _PhotoFallback();
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Image.network(
              value,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _PhotoFallback(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return const _PhotoFallback();
              },
            ),
          ),
        );
      },
      loading: () => const _PhotoFallback(),
      error: (_, _) => const _PhotoFallback(),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colors.onSurfaceVariant.withAlpha(0x14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        size: 24,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  const _CardActionButton({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        backgroundColor: background,
        foregroundColor: foreground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: theme.textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: Icon(icon, size: 16),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
